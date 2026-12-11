local opt = vim.opt

vim.diagnostic.config({ virtual_text = true })

--- NOTE: General
opt.clipboard = "unnamedplus"

-- NOTE: Local window
opt.number = true
opt.termguicolors = true
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

-- NOTE: Tabs, indent
opt.expandtab = true -- Use spaces instead of tabs
opt.shiftwidth = 4 -- Shift 4 spaces when tab
opt.tabstop = 4 -- 1 tab == 4 spaces
opt.smartindent = false -- Autoindent new lines

--- NOTE: Local buffer
opt.swapfile = false

-- NOTE: md-render renders at window width up to this cap; keep it high so
-- in-window renders fill a wide screen. Lower it if prose lines feel too long.
vim.g.md_render_max_width = 300
