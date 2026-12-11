return {
  { "mason-org/mason.nvim", opts = {} },
  {
    "williamboman/mason-lspconfig.nvim",
    opts = {
      ensure_installed = {
        "lua_ls", --- lua
        "clangd", --- c/c++
        "kotlin_language_server", --- Kotlin
        "sqls", --- SQL
        "ts_ls", --- TS/JS
        "svelte", --- Svelte
         "html", --- HTML (vscode-html-language-server)
         "cssls", --- CSS (vscode-css-language-server)
         "jsonls", --- JSON (vscode-json-language-server)
         "eslint", --- ESLint (vscode-eslint-language-server)
         "emmet_language_server", --- Emmet
         "tailwindcss", --- Tailwind CSS
      },
    },
  },
  {
    "williamboman/mason-nvim-dap.nvim",
    opts = {
      ensure_installed = {
        "codelldb",
      },
    },
  },
  {
    "zapling/mason-conform.nvim",
    opts = {
      ensure_installed = {
         "stylua",
         "clang_format",
         "prettier",
      },
    },
  },
}
