return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "saghen/blink.cmp" },
      {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
          library = { "lazy.nvim" },
        },
      },
    },
    config = function()
      local servers = require("config.lsp.servers")

      -- Shared capabilities for every server
      vim.lsp.config("*", {
        capabilities = require("config.lsp").capabilities,
      })

      -- Shared on_attach logic, applied once for every attached server
      local group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = group,
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client then
            require("config.lsp").on_attach(client, ev.buf)
          end
        end,
      })

      -- Enable servers and apply per-server overrides from config/lsp/servers/
      for _, name in ipairs(servers) do
        local ok, cfg = pcall(require, "config.lsp.servers." .. name)
        if ok and cfg then
          vim.lsp.config(name, cfg)
        end
        vim.lsp.enable(name)
      end
    end,
  },
}
