local M = {}

function M.cmd(binary, args)
  return function(dispatchers, config)
    local root_dir = config.root_dir or vim.fn.getcwd()
    local local_binary = vim.fs.joinpath(root_dir, "node_modules", ".bin", binary)
    local command = { binary, unpack(args or {}) }

    if vim.fn.executable(local_binary) == 1 then
      command[1] = local_binary
    end

    return vim.lsp.rpc.start(command, dispatchers, {
      cwd = root_dir,
    })
  end
end

return M
