local M = {}

--- Start luau-lsp with the Roblox type definitions vendored in the project.
---
--- Mirrors config.lsp.npm.cmd: the binary comes from PATH, the project-specific
--- file comes from the LSP root. luau-lsp does not ship the Roblox definitions
--- and will not download them, so without --definitions every Roblox global
--- (Color3, Instance, task, ...) reports as an unknown global.
function M.cmd(dispatchers, config)
  local root_dir = config.root_dir or vim.fn.getcwd()
  local definitions = vim.fs.joinpath(root_dir, "vendor", "globalTypes.d.luau")
  local command = { "luau-lsp", "lsp" }

  if vim.fn.filereadable(definitions) == 1 then
    vim.list_extend(command, { "--definitions:@roblox=" .. definitions })
  end

  return vim.lsp.rpc.start(command, dispatchers, {
    cwd = root_dir,
  })
end

return M
