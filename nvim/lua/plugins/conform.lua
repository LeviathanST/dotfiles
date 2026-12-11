return {
  "stevearc/conform.nvim",
  event = { "BufEnter" },
  config = function()
    require("conform").setup({
      formatters_by_ft = {
        lua = { "stylua" },
        c = { "clang_format" },
         kotlin = { "ktlint" },
         javascript = { "prettier" },
         javascriptreact = { "prettier" },
         typescript = { "prettier" },
         typescriptreact = { "prettier" },
         css = { "prettier" },
         html = { "prettier" },
         json = { "prettier" },
         jsonc = { "prettier" },
         svelte = { "prettier" },
        http = { "kulala-fmt" },
      },
      format_on_save = {
        lsp_format = "fallback",
        timeout_ms = 3000,
      },
    })
  end,
}
