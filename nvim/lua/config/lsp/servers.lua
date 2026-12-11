--- LSP servers to enable. Per-server overrides live in
--- lua/config/lsp/servers/<server-name>.lua and are loaded automatically.
return {
  "ts_ls",
  "html",
  "cssls",
  "jsonls",
  "eslint",
  "emmet_language_server",
  "lua_ls",
  "luau_lsp",
  "clangd",
  "kotlin_language_server",
  "marksman",
  "sqls",
  "svelte",
  "zls",
  "rust-analyzer",
  "tailwindcss",
  -- "basedpyright", -- enable for Python (override config exists)
}
