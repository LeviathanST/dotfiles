return {
  "delphinus/md-render.nvim",
  version = "*",
  cmd = { "MdRender" },
  keys = {
    { "<leader>mp", "<Plug>(md-render-preview)", desc = "Markdown preview (float)" },
    { "<leader>mt", "<Plug>(md-render-preview-tab)", desc = "Markdown preview (tab)" },
    { "<leader>ms", "<Plug>(md-render-split)", desc = "Markdown source + render split" },
    { "<leader>mo", "<Plug>(md-render-toggle)", desc = "Markdown toggle render in place" },
    { "<leader>md", "<Plug>(md-render-demo)", desc = "Markdown render demo" },
  },
}
