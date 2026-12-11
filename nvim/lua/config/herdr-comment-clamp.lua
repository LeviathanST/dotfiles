-- Clamp the citation of a herdr-nvim comment to the lines its buffer still
-- has. An extmark can outlive the lines it pointed at: `:e!` after the file
-- shrank on disk (an agent rewrote it) leaves the mark at its old row, and an
-- edit that deletes the annotated tail can collapse a column span past the
-- last line. Upstream reads that geometry with `nvim_buf_get_text`, which
-- throws "Index out of bounds" -- one stale comment then fails every send.
--
-- Upstream has no clamp (ChmaraX/herdr-nvim). Wrapping the public readers here
-- keeps the fix in this config, where `:Lazy update` cannot overwrite it. The
-- comment keeps its text; only the citation falls back to the nearest lines
-- that still exist. Delete this module once upstream clamps in `resolve`.

local M = {}

local comments = require("herdr-nvim.comments")

local function line_len(bufnr, line)
  local text = vim.api.nvim_buf_get_lines(bufnr, line - 1, line, false)[1]
  return text and #text or 0
end

-- Mutates and returns one comment table; resolve builds a fresh one per call.
local function clamp(c)
  if not c or not vim.api.nvim_buf_is_valid(c.bufnr) then return c end
  local count = vim.api.nvim_buf_line_count(c.bufnr)
  c.start_line = math.min(math.max(c.start_line, 1), count)
  c.end_line = math.min(math.max(c.end_line, c.start_line), count)
  if c.cols then
    local c1 = math.min(math.max(c.cols[1], 0), line_len(c.bufnr, c.start_line))
    local c2 = math.min(math.max(c.cols[2], 0), line_len(c.bufnr, c.end_line))
    -- A deleted sub-line span collapses onto one column and keeps an empty
    -- snippet, the same shape upstream already yields for a deleted span.
    if c.end_line == c.start_line and c2 < c1 then c2 = c1 end
    c.cols = { c1, c2 }
  end
  return c
end

function M.install()
  -- The flag lives on the module table, not on this one: a lazy reload replaces
  -- that table and the wrappers with it, so a stale flag here would skip them.
  if comments._config_clamped then return end
  comments._config_clamped = true

  local get, list = comments.get, comments.list

  comments.get = function(id) return clamp(get(id)) end

  comments.list = function()
    local out = list()
    for _, c in ipairs(out) do clamp(c) end
    -- Clamping can move a stale comment up, so restore the file/line order the
    -- list float and the prompt payload both read.
    table.sort(out, function(a, b)
      if a.file ~= b.file then return a.file < b.file end
      return a.start_line < b.start_line
    end)
    return out
  end

  -- Rebuilt on top of the clamped get: upstream's version resolves the raw
  -- geometry itself, which is exactly the read that throws.
  comments.snippet = function(id)
    local c = comments.get(id)
    if not c then return nil end
    if c.cols then
      return vim.api.nvim_buf_get_text(c.bufnr, c.start_line - 1, c.cols[1], c.end_line - 1, c.cols[2], {})
    end
    return vim.api.nvim_buf_get_lines(c.bufnr, c.start_line - 1, c.end_line, false)
  end
end

return M
