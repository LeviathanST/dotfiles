return {
  "sindrets/diffview.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  cmd = {
    "DiffviewOpen",
    "DiffviewClose",
    "DiffviewToggleFiles",
    "DiffviewFocusFiles",
    "DiffviewRefresh",
    "DiffviewFileHistory",
  },
  keys = {
    { "<leader>gr", "<cmd>DiffviewOpen HEAD<CR>", desc = "Diffview (working tree vs HEAD)" },
  },
  opts = {
    enhanced_diff_hl = true,
    file_panel = {
      win_config = { position = "bottom", height = 12 },
    },
    view = {
      default = {
        layout = "diff2_horizontal",
        winbar_info = true,
      },
    },
    hooks = {
      diff_buf_read = function(_bufnr)
        vim.opt_local.wrap = false
      end,
    },
    keymaps = {
      view = {
        {
          "n",
          "q",
          function()
            vim.cmd.DiffviewClose()
          end,
          { desc = "Đóng Diffview, về màn hình thường" },
        },
        {
          "n",
          "c",
          function()
            require("diffview.actions").goto_file_edit()
            vim.schedule(function()
              local ok, hn = pcall(require, "herdr-nvim")
              if ok and hn and hn.comment_line then hn.comment_line() end
            end)
          end,
          { desc = "Herdr: nhảy về file thật và comment dòng này" },
        },
        {
          "x",
          "c",
          function()
            local first = math.min(vim.fn.line("v"), vim.fn.line("."))
            local last = math.max(vim.fn.line("v"), vim.fn.line("."))
            require("diffview.actions").goto_file_edit()
            vim.schedule(function()
              vim.fn.setpos("'<", { 0, first, 1, 0 })
              vim.fn.setpos("'>", { 0, last, 1, 0 })
              vim.api.nvim_win_set_cursor(0, { first, 0 })
              local ok, hn = pcall(require, "herdr-nvim")
              if ok and hn and hn.comment_selection then hn.comment_selection() end
            end)
          end,
          { desc = "Herdr: nhảy về file thật và comment vùng chọn" },
        },
      },
      file_panel = {
        {
          "n",
          "q",
          function()
            vim.cmd.DiffviewClose()
          end,
          { desc = "Đóng Diffview, về màn hình thường" },
        },
      },
    },
  },
}
