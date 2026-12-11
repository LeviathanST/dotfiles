-- Herdr Review trong nvim: đọc <git-dir>/herdr-review.json (store dùng chung
-- với pane Herdr Review và plugin opencode), liệt kê topics và file dirty
-- chưa ghi topic trong một float điều hướng bằng j/k.
--
-- Phím trong float: Enter mở file, c comment qua herdr-nvim, s stage/unstage,
-- r ghi topic cho file dưới cursor, R ghi một topic gom toàn bộ file
-- unattributed, g refresh, q đóng. Ghi topic gọi CLI `herdr-review` trong
-- PATH để store tự kiểm tra file dirty và tự bắt diff hunk.

local M = {}

local float = { buf = nil, win = nil, prev_win = nil, rows = {}, state = nil }

local function join2(a, b)
  return a:gsub("/$", "") .. "/" .. b:gsub("^/", "")
end

local function git(args, cwd)
  local out = vim.system({ "git", unpack(args) }, { cwd = cwd, text = true }):wait(8000)
  if out.code ~= 0 then return nil end
  return out.stdout or ""
end

local function base_dir()
  local name = vim.api.nvim_buf_get_name(0)
  if name ~= "" then return vim.fn.fnamemodify(name, ":h") end
  return vim.fn.getcwd()
end

function M.root()
  local out = git({ "rev-parse", "--show-toplevel" }, base_dir())
  if not out then return nil end
  out = vim.trim(out)
  return out ~= "" and out or nil
end

local function read_store(root)
  local git_dir = git({ "rev-parse", "--absolute-git-dir" }, root)
  if not git_dir then return { topics = {}, threads = {} } end
  local path = join2(vim.trim(git_dir), "herdr-review.json")
  local f = io.open(path, "r")
  if not f then return { topics = {}, threads = {} } end
  local text = f:read("*a")
  f:close()
  local ok, doc = pcall(vim.json.decode, text)
  if not ok or type(doc) ~= "table" then return { topics = {}, threads = {} } end
  doc.topics = doc.topics or {}
  doc.threads = doc.threads or {}
  return doc
end

local function dirty_files(root)
  local out = git({ "status", "--porcelain=v1", "-z", "--untracked-files=all" }, root)
  if not out then return {} end
  local files = {}
  local tokens = vim.split(out, "\0", { plain = true })
  local i = 1
  while i <= #tokens do
    local tok = tokens[i]
    if tok ~= "" then
      local status, path = tok:sub(1, 2), tok:sub(4)
      if status:find("[RC]") then i = i + 1 end -- token sau là path gốc, bỏ qua
      if path ~= "" then table.insert(files, path) end
    end
    i = i + 1
  end
  return files
end

local function rel(path, root)
  if path:sub(1, #root + 1) == root .. "/" then return path:sub(#root + 2) end
  return path
end

--- Toàn bộ dữ liệu cho float: store, file dirty và phần chưa ghi topic.
function M.collect(root)
  root = root or M.root()
  if not root then return nil end
  local doc = read_store(root)
  local dirty = dirty_files(root)
  local covered = {}
  for _, t in ipairs(doc.topics) do
    for _, f in ipairs(t.files or {}) do
      covered[rel(tostring(f.filePath), root)] = true
    end
  end
  local unattributed = {}
  for _, p in ipairs(dirty) do
    if not covered[p] then table.insert(unattributed, p) end
  end
  local branch = git({ "branch", "--show-current" }, root)
  return {
    root = root,
    doc = doc,
    dirty = dirty,
    unattributed = unattributed,
    branch = branch and vim.trim(branch) or "",
  }
end

--- Số file dirty chưa ghi topic, cho statusline tự gọi khi cần.
function M.status()
  local st = M.collect()
  if not st then return "" end
  return "hr:" .. #st.unattributed
end

local function first_line_of(item)
  local range = item.lineRange or ""
  local n = range:match("L(%d+)")
  return n and tonumber(n) or 1
end

function M.lines_for(state)
  local doc, lines, rows = state.doc, {}, {}
  local function add(text, item)
    table.insert(lines, text)
    rows[#lines] = item
  end

  add(("Herdr Review  branch:%s  dirty:%d  topics:%d"):format(
    state.branch ~= "" and state.branch or "-",
    #state.dirty,
    #doc.topics
  ), { kind = "header" })
  add("Overview: " .. (doc.overview and doc.overview.text or "(chua co, dung r de ghi)"), { kind = "overview" })
  add(
    "Commit: "
      .. (doc.suggestedCommit and doc.suggestedCommit.subject or "(chua co)"),
    { kind = "commit" }
  )
  add("", { kind = "blank" })

  for ti, topic in ipairs(doc.topics) do
    add(("== Topic %d: %s"):format(ti, tostring(topic.title or "")), { kind = "topic", topic = topic })
    if topic.rationale and topic.rationale ~= "" then
      add("   " .. tostring(topic.rationale), { kind = "rationale", topic = topic })
    end
    for _, f in ipairs(topic.files or {}) do
      local meta = {}
      if f.summary and f.summary ~= "" then table.insert(meta, tostring(f.summary)) end
      if f.lineRange and f.lineRange ~= "" then table.insert(meta, tostring(f.lineRange)) end
      add(("   %s  %s"):format(tostring(f.filePath), table.concat(meta, "  ")), {
        kind = "file",
        file = rel(tostring(f.filePath), state.root),
        topic = topic,
        file_entry = f,
      })
    end
  end

  if #state.unattributed > 0 then
    add(("== Unattributed (%d file chua ghi topic)"):format(#state.unattributed), { kind = "unattributed_header" })
    for _, p in ipairs(state.unattributed) do
      add(("   %s"):format(p), { kind = "file", file = p })
    end
  end

  add("", { kind = "blank" })
  add("Enter mo file | d diffview cua topic | c comment | s stage | r ghi topic file nay | R gom unattributed | g refresh | q dong", {
    kind = "help",
  })
  return lines, rows
end

local function close_float()
  if float.win and vim.api.nvim_win_is_valid(float.win) then
    vim.api.nvim_win_close(float.win, true)
  end
  if float.buf and vim.api.nvim_buf_is_valid(float.buf) then
    vim.api.nvim_buf_delete(float.buf, { force = true })
  end
  float.win, float.buf = nil, nil
  if float.prev_win and vim.api.nvim_win_is_valid(float.prev_win) then
    vim.api.nvim_set_current_win(float.prev_win)
  end
end

local function open_file(item, state)
  local path = join2(state.root, item.file)
  close_float()
  vim.cmd.edit(vim.fn.fnameescape(path))
  local line = item.file_entry and first_line_of(item.file_entry) or 1
  if line > 1 then
    pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
  end
end

local function comment_item(item, state)
  open_file(item, state)
  local line = item.file_entry and first_line_of(item.file_entry) or 1
  pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
  local ok, hn = pcall(require, "herdr-nvim")
  if ok and hn and hn.comment_line then
    hn.comment_line()
  else
    vim.notify("herdr-review: herdr-nvim khong san sang de comment", vim.log.levels.WARN)
  end
end

local function stage_item(item, state)
  local rel_path = item.file
  local staged = git({ "diff", "--cached", "--name-only" }, state.root) or ""
  local is_staged = false
  for line in staged:gmatch("[^\n]+") do
    if line == rel_path then is_staged = true end
  end
  if is_staged then
    git({ "restore", "--staged", "--", rel_path }, state.root)
  else
    git({ "add", "--", rel_path }, state.root)
  end
  M.refresh()
end

--- Ghi topic qua CLI. opts: { title, overview, rationale, commit, files }
function M.record(opts, cb)
  local args = {
    "herdr-review", "topic",
    "--title", opts.title or "",
    "--overview", opts.overview or "",
    "--files", table.concat(opts.files or {}, ","),
    "--agent", "opencode",
  }
  if opts.rationale and opts.rationale ~= "" then
    table.insert(args, "--rationale")
    table.insert(args, opts.rationale)
  end
  if opts.commit and opts.commit ~= "" then
    table.insert(args, "--commit")
    table.insert(args, opts.commit)
  end
  vim.system(args, { cwd = opts.root, text = true }, function(out)
    vim.schedule(function()
      if cb then cb(out.code == 0, ((out.stdout or "") .. (out.stderr or "")):gsub("%s+$", "")) end
    end)
  end)
end

local function prompt_record(files, state)
  vim.ui.input({ prompt = "Topic title: " }, function(title)
    if not title or title == "" then return end
    vim.ui.input({ prompt = "Commit subject (Enter de bo qua): " }, function(commit)
      vim.ui.input({ prompt = "Rationale (Enter de bo qua): " }, function(rationale)
        local overview = state.doc.overview and state.doc.overview.text or title
        M.record({
          root = state.root,
          title = title,
          overview = overview,
          rationale = rationale,
          commit = commit,
          files = files,
        }, function(ok, msg)
          vim.notify("herdr-review: " .. msg, ok and vim.log.levels.INFO or vim.log.levels.ERROR)
          M.refresh()
        end)
      end)
    end)
  end)
end

local function current_item()
  if not float.win or not vim.api.nvim_win_is_valid(float.win) then return nil end
  local row = vim.api.nvim_win_get_cursor(float.win)[1]
  return float.rows[row], row
end

function M.refresh()
  if not float.buf or not vim.api.nvim_buf_is_valid(float.buf) then return end
  local cursor_row = float.win and vim.api.nvim_win_is_valid(float.win) and vim.api.nvim_win_get_cursor(float.win)[1] or 1
  local state = M.collect(float.state and float.state.root or nil)
  if not state then return end
  float.state = state
  local lines, rows = M.lines_for(state)
  float.rows = rows
  vim.api.nvim_buf_set_option(float.buf, "modifiable", true)
  vim.api.nvim_buf_set_lines(float.buf, 0, -1, false, lines)
  vim.api.nvim_buf_set_option(float.buf, "modifiable", false)
  local target = math.min(cursor_row, #lines)
  if float.win and vim.api.nvim_win_is_valid(float.win) then
    pcall(vim.api.nvim_win_set_cursor, float.win, { target, 0 })
  end
end

function M.open()
  if float.win and vim.api.nvim_win_is_valid(float.win) then
    close_float()
    return
  end
  local state = M.collect()
  if not state then
    vim.notify("herdr-review: thu muc hien tai khong nam trong git repo", vim.log.levels.WARN)
    return
  end
  float.state = state
  float.prev_win = vim.api.nvim_get_current_win()

  local lines, rows = M.lines_for(state)
  float.rows = rows

  local buf = vim.api.nvim_create_buf(false, true)
  float.buf = buf
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_set_option(buf, "buftype", "nofile")
  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(buf, "swapfile", false)
  vim.api.nvim_buf_set_option(buf, "modifiable", false)

  local width = math.min(110, vim.o.columns - 4)
  local height = math.min(#lines + 2, vim.o.lines - 4)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.max(1, math.floor((vim.o.lines - height) / 2)),
    col = math.max(1, math.floor((vim.o.columns - width) / 2)),
    style = "minimal",
    border = "rounded",
    title = " Herdr Review ",
  })
  float.win = win

  local first_file_row = 1
  for i, item in ipairs(rows) do
    if item.kind == "file" then
      first_file_row = i
      break
    end
  end
  vim.api.nvim_win_set_cursor(win, { first_file_row, 0 })

  local function map(key, fn)
    vim.keymap.set("n", key, fn, { buffer = buf, nowait = true, silent = true })
  end

  map("q", close_float)
  map("<Esc>", close_float)
  map("g", function() M.refresh() end)
  map("<CR>", function()
    local item = current_item()
    if item and item.kind == "file" then
      open_file(item, float.state)
    end
  end)
  map("c", function()
    local item = current_item()
    if item and item.kind == "file" then
      comment_item(item, float.state)
    end
  end)
  map("s", function()
    local item = current_item()
    if item and item.kind == "file" then
      stage_item(item, float.state)
    end
  end)
  map("d", function()
    local item = current_item()
    local st = float.state
    if not item or not st then return end
    local files = nil
    if item.kind == "file" then
      if item.topic then
        files = {}
        for _, f in ipairs(item.topic.files or {}) do
          table.insert(files, rel(tostring(f.filePath), st.root))
        end
      else
        files = { item.file }
      end
    elseif item.kind == "topic" or item.kind == "rationale" then
      files = {}
      for _, f in ipairs(item.topic.files or {}) do
        table.insert(files, rel(tostring(f.filePath), st.root))
      end
    elseif item.kind == "unattributed_header" then
      files = st.unattributed
    end
    if not files or #files == 0 then return end
    local cmd = "DiffviewOpen HEAD -- " .. table.concat(vim.tbl_map(vim.fn.fnameescape, files), " ")
    close_float()
    vim.cmd(cmd)
  end)
  map("r", function()
    local item = current_item()
    if item and item.kind == "file" then
      prompt_record({ item.file }, float.state)
    end
  end)
  map("R", function()
    local st = float.state
    if st and #st.unattributed > 0 then
      prompt_record(st.unattributed, st)
    end
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("HerdrReview", function() M.open() end, { desc = "Herdr Review: topics va file chua ghi topic" })
  vim.api.nvim_create_user_command("HerdrReviewRecord", function()
    local name = vim.api.nvim_buf_get_name(0)
    local state = M.collect()
    if not state or name == "" then
      vim.notify("herdr-review: khong xac dinh duoc file hoac repo", vim.log.levels.WARN)
      return
    end
    prompt_record({ rel(name, state.root) }, state)
  end, { desc = "Herdr Review: ghi topic cho file hien tai" })

end

return M
