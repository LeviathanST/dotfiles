return {
  adapter = {
    type = "server",
    port = "${port}",
    executable = {
      command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
      args = { "--port", "${port}" },
    },
  },
  configurations = {
    {
      name = "Debug Test",
      type = "codelldb",
      request = "launch",
      program = function()
        return vim.fn.input("Path to executable: ", "${workspaceFolder}/", "file")
      end,
      cwd = "${workspaceFolder}",
    },
  },
}
