-- Queue herdr-nvim comments for an agent that is still working, and deliver
-- them when its turn ends.
--
-- herdr-nvim's own send warns "sending anyway" and sends into a mid-turn agent.
-- This replaces that with a wait, because a comment landing in the middle of a
-- turn is worse than the same comment arriving ninety seconds late.
--
-- `agents.send` is where every delivery ends up, but it does not know the agent
-- object, so the queue lives one level up: send_all resolves the agent first
-- (same rules as upstream: lone agent, lone agent in this tab, else the picker)
-- and asks `hc wait` to tell it when the turn ends.
--
-- Nothing is written to disk. A queued comment is still in herdr-nvim's memory
-- comment store, so it keeps its `●` marker and follows edits; if nvim exits
-- first, it goes with it, which is the plugin's own design.

local M = {}

local hn = require("herdr-nvim")
local agents = require("herdr-nvim.agents")
local comments = require("herdr-nvim.comments")
local prompt = require("herdr-nvim.prompt")

M.config = {
  -- Seconds to wait for a turn to end before giving up and keeping the comment.
  -- `hc wait --timeout` ends the process with reason "timeout" and the agent
  -- still working, so this is our own deadline, not a poll interval.
  timeout = 120,
  enabled = true,
}

-- terminal address -> { agent, ids, opts }, one job per agent
local pending = {}
-- terminal address -> SystemObj, while one `hc wait` is in flight
local waiting = {}

local function notify(text, level)
  vim.notify("herdr-nvim: " .. text, level or vim.log.levels.INFO)
end

-- Tab name per terminal address. The core keeps a `where` label ("space / tab")
-- on every terminal; the space is the one this list is already filtered by, so
-- only the tab half is worth showing. One `hc connect` for all of them.
function M.tab_names()
  local hc = require("herdr-nvim.hc")
  local res = hc.call({ { "terminal.list", vim.empty_dict() } })
  local first = type(res) == "table" and res[1] or nil
  local terminals = type(first) == "table" and first.terminals or nil
  local out = {}
  for _, t in ipairs(terminals or {}) do
    local labels = type(t.labels) == "table" and t.labels or {}
    local where = labels.where
    if type(where) == "string" and where ~= "" then
      out[t.address] = where:match("^.- / (.+)$") or where
    end
  end
  return out
end

-- An agent is named by its tab and its status, nothing else: the tab tells two
-- agents in one space apart, and the status is why a job is waiting. agents.kind
-- and the folder tail say nothing an agent and its tab do not already say.
-- `state` overrides the snapshot, which is stale once a queued job goes out.
function M.format_agent(agent, tabs, state)
  local name = tabs and tabs[agent.pane_id]
  if not name or name == "" then
    name = agent.cwd ~= "" and vim.fn.fnamemodify(agent.cwd, ":t") or agent.kind
  end
  return string.format("%s (%s)", name, state or agent.status)
end

local function pick(agent_list, tabs, on_choice)
  vim.ui.select(agent_list, {
    prompt = "Send to agent",
    format_item = function(a) return M.format_agent(a, tabs) end,
  }, function(a)
    if a then on_choice(a) end
  end)
end

local function hc_bin()
  return require("herdr-nvim.hc").bin()
end

-- A comment can outlive the lines it pointed at: the file was rewritten on
-- disk and reloaded, say. The plugin clamps the citation, but a snippet that
-- still finds nothing to read must not take the whole batch down: the note
-- goes out without the code under it rather than not at all.
local function safe_snippet(c)
  local ok, snippet = pcall(comments.snippet, c.id)
  if ok then return snippet end
  notify(string.format("cannot read %s:%d-%d; sending its note without the code",
    vim.fn.fnamemodify(c.file, ":t"), c.start_line, c.end_line), vim.log.levels.WARN)
  return {}
end

-- The comment ids as they are now: a queued id that moved is re-resolved, and
-- one the person deleted is dropped rather than sent with a stale location.
local function items_from(ids)
  local out = {}
  for _, id in ipairs(ids) do
    local c = comments.get(id)
    if c then
      table.insert(out, { comment = c, snippet = safe_snippet(c) })
    end
  end
  return out
end

local function payload_for(agent, items)
  local first = items[1] and items[1].comment.file or ""
  local cwd = first ~= "" and vim.fn.fnamemodify(first, ":h") or nil
  return prompt.format(items, { header_context = hn._git_context(cwd), cwd = agent.cwd })
end

local function clear(items)
  for _, item in ipairs(items) do
    hn.delete_comment(item.comment)
  end
end

local function send_now(agent, items, opts, state, tabs)
  local ok, err = agents.send(agent.pane_id, payload_for(agent, items), opts)
  if not ok then
    notify(err or "send failed", vim.log.levels.ERROR)
    return false
  end
  if hn.config.clear_after_send then clear(items) end
  notify(string.format("%s: sent %d comment(s)", M.format_agent(agent, tabs, state), #items))
  return true
end

-- Stop watching an agent: the job went out another way, or the person asked
-- again and it is no longer working.
function M.drop(addr)
  pending[addr] = nil
  local proc = waiting[addr]
  waiting[addr] = nil
  if proc then pcall(function() proc:kill(9) end) end
end

local function flush(addr, state, tabs)
  local job = pending[addr]
  pending[addr] = nil
  waiting[addr] = nil
  if not job then return end
  local items = items_from(job.ids)
  if #items == 0 then
    notify("nothing left to send; the queued comment(s) are gone")
    return
  end
  send_now(job.agent, items, job.opts, state, tabs)
end

local function last_reply(out)
  local found
  for line in (out or ""):gmatch("[^\n]+") do
    local ok, msg = pcall(vim.json.decode, line)
    if ok and type(msg) == "table" and msg.terminal then found = msg end
  end
  return found
end

-- The status to show, and a short note explaining it, from one `hc wait` reply.
local function outcome(msg, code)
  if not msg then return "wait failed", string.format(" (exit %s)", tostring(code)) end
  local state = msg.status or msg.reason or "unknown"
  if state == "blocked" then return state, " (waiting for you)" end
  if state == "error" then return state, " (reported an error)" end
  if msg.reason == "timeout" then
    return "working", string.format(" (after %ds)", M.config.timeout)
  end
  if msg.reason == "exit" then return "exited", "" end
  if msg.reason == "output" then return state, " (printed output)" end
  return tostring(state), ""
end

local function on_wait(addr, res)
  if waiting[addr] == nil then return end
  local job = pending[addr]
  if not job then
    waiting[addr] = nil
    return
  end
  local msg = last_reply(res.stdout)
  local state = type(msg) == "table" and msg.status or nil
  local tabs = M.tab_names()
  if msg and msg.ended and (state == "idle" or state == "done") then
    flush(addr, state, tabs)
    return
  end
  -- Kept, not dropped: the person may still want to send them, and the `●`
  -- markers make that visible. A later `<leader>as` merges into this job.
  waiting[addr] = nil
  local shown, note = outcome(msg, res.code)
  notify(string.format("%s: %d comment(s) kept%s",
    M.format_agent(job.agent, tabs, shown), #job.ids, note), vim.log.levels.WARN)
end

local function schedule(addr)
  if waiting[addr] ~= nil then return end
  local ok, proc = pcall(vim.system,
    { hc_bin(), "wait", addr, "--json", "--timeout", tostring(M.config.timeout) },
    { text = true },
    function(res) vim.schedule(function() on_wait(addr, res) end) end)
  if not ok then
    notify("cannot run hc wait: " .. tostring(proc), vim.log.levels.ERROR)
    return
  end
  waiting[addr] = proc
end

function M.enqueue(agent, list, opts, tabs)
  local addr = agent.pane_id
  local job = pending[addr]
  if not job then
    job = { agent = agent, ids = {}, opts = opts }
    pending[addr] = job
  end
  job.agent = agent
  job.opts = opts
  local seen = {}
  for _, id in ipairs(job.ids) do seen[id] = true end
  for _, c in ipairs(list) do
    if not seen[c.id] then
      table.insert(job.ids, c.id)
      seen[c.id] = true
    end
  end
  schedule(addr)
  notify(string.format("%s: %d comment(s) queued, up to %ds",
    M.format_agent(agent, tabs, "working"), #job.ids, M.config.timeout), vim.log.levels.WARN)
end

-- Same contract as herdr-nvim's own send_all: resolve one agent, or ask.
function M.send_all(opts)
  opts = opts or {}
  if not M.config.enabled then return hn.send_all(opts) end
  local list = comments.list()
  if #list == 0 then
    notify("no comments to send")
    return
  end
  local agent_list, err = agents.list()
  if not agent_list then
    notify(err, vim.log.levels.ERROR)
    return
  end
  if #agent_list == 0 then
    notify("no herdr agents found", vim.log.levels.WARN)
    return
  end
  local tabs = M.tab_names()
  local function deliver(agent)
    if agent.status == "working" then
      M.enqueue(agent, list, opts, tabs)
      return
    end
    -- The comment went out by the direct path, so any older queued copy of it
    -- must not go out a second time.
    M.drop(agent.pane_id)
    send_now(agent, items_from(vim.tbl_map(function(c) return c.id end, list)), opts, nil, tabs)
  end
  local agent = agents.resolve(agent_list)
  if agent then
    deliver(agent)
  else
    pick(agent_list, tabs, deliver)
  end
end

function M.pending(addr)
  local job = pending[addr]
  return job and job.ids or nil
end

-- keymaps = false upstream: these are the same seven keys, with two of them
-- going through the queue.
function M.install(user)
  M.config = vim.tbl_extend("force", M.config, user or {})
  if M._installed then return end
  M._installed = true
  local p = "<leader>a"
  vim.keymap.set("n", p .. "c", hn.comment_line, { desc = "herdr-nvim: comment line" })
  vim.keymap.set("x", p .. "c", hn.comment_selection, { desc = "herdr-nvim: comment selection" })
  vim.keymap.set("n", p .. "l", hn.list_comments, { desc = "herdr-nvim: list comments" })
  vim.keymap.set("n", p .. "s", function() M.send_all({ submit = false }) end,
    { desc = "herdr-nvim: paste comments to agent (queues while it works)" })
  vim.keymap.set("n", p .. "S", function() M.send_all({ submit = true }) end,
    { desc = "herdr-nvim: send comments to agent (queues while it works)" })
  vim.keymap.set("n", p .. "i", hn.ref_line, { desc = "herdr-nvim: reference line at agent cursor" })
  vim.keymap.set("x", p .. "i", hn.ref_selection, { desc = "herdr-nvim: reference selection at agent cursor" })
end

return M
