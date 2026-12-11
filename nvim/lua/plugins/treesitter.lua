return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  -- Parsers install into stdpath("data")/site (see :TSInstall).
  -- Highlighting is handled by Neovim core; this plugin only manages
  -- parsers and ships queries.
}
