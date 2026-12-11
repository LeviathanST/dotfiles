-- Skip linters whose binary is not installed/available.
-- Without this, nvim-lint notifies an ENOENT error on every save.
---@param linter table
---@return boolean
local function linter_available(linter)
  local cmd = linter.cmd
  if type(cmd) == "function" then
    cmd = cmd()
  end
  if type(cmd) == "table" then
    cmd = cmd[1]
  end
  if type(cmd) ~= "string" or cmd == "" then
    return false
  end
  if cmd:match("[/\\]") then
    return vim.uv.fs_stat(cmd) ~= nil
  end
  return vim.fn.executable(cmd) == 1
end

vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
  callback = function()
    -- nvim-lint is loaded lazily (plugin), so require here, not at init
    require("lint").try_lint(nil, { filter = linter_available })
  end,
})

-- Start treesitter highlighting when parser + queries are available.
-- Neovim core only auto-starts for a few filetypes (e.g. lua via its
-- ftplugin); nvim-treesitter no longer manages highlighting.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    local ft = vim.bo[ev.buf].filetype
    if ft ~= "" and vim.treesitter.query.get(ft, "highlights") ~= nil then
      pcall(vim.treesitter.start, ev.buf)
    end
  end,
})
