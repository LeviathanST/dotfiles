return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio",
  },
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")
    local cfg = require("config.dap")

    dapui.setup()
    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end

    dap.adapters.codelldb = cfg.adapter
    dap.configurations.c = cfg.configurations

    local map = vim.keymap.set
    map("n", "<leader>dt", "<Cmd>lua require'dap'.toggle_breakpoint()<CR>", { noremap = true })
    map("n", "<leader>dc", "<Cmd>lua require'dap'.continue()<CR>", { noremap = true })
    map("n", "<leader>dT", "<Cmd>lua require'dap'.terminate()<CR>", { noremap = true })
    map("n", "<leader>dn", "<Cmd>lua require'dap'.step_over()<CR>", { noremap = true })
    map("n", "<leader>dN", "<Cmd>lua require'dap'.step_into()<CR>", { noremap = true })
  end,
}
