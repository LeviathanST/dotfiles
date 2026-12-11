# Introduction
- This is my personal dotfiles, open-sourced for
anyone who share my passion for customization and
Neovim. I hope this project fosters collaboration
-- fell free to contribute through pull request or
open issues to discuss ideas and improvements. My
goal is create a Neovim config tailored to my
needs while keeping it free and accessible for
everyone to use and enhances together.
# Features
- Colorscheme [Tokyonight](https://github.com/folke/tokyonight.nvim)
- Filesystem sidebar [NeoTree](https://github.com/nvim-neo-tree/neo-tree.nvim)
- Plugin manager [LazyNvim](https://github.com/folke/lazy.nvim)
- Formatter [Conform](https://github.com/stevearc/conform.nvim)
- LSP completion [blink.cmp](https://github.com/Saghen/blink.cmp)
- Fuzzy finder with beautiful UI [Snacks ecosystem](https://github.com/folke/snacks.nvim)
- Smooth scrolling [Neoscroll](https://github.com/karb94/neoscroll.nvim)
- Indent [Snacks.indent](https://github.com/folke/snacks.nvim/blob/main/docs/indent.md)
# Structure
```
~/.config/nvim/
├── init.lua                   # Entry point: config requires + lazy setup
└── lua/
    ├── config/                # Your own code, not plugins
    │   ├── options.lua        # General options (vim.opt)
    │   ├── mappings.lua       # Global keybindings
    │   ├── autocmds.lua       # Autocommands (lint on save)
    │   ├── lsp.lua            # Shared LSP on_attach + capabilities
    │   ├── dap.lua            # DAP adapters + configurations
    │   └── lsp/
    │       ├── servers.lua    # LSP servers to enable
    │       └── servers/       # Per-server overrides (keyed by server name)
    └── plugins/               # Plugin management — one file per plugin
        ├── lsp.lua            # lspconfig wiring
        ├── dap.lua            # nvim-dap
        ├── mason.lua          # LSP, DAP installer
        └── ...                # All plugins
```
# Which technology ecosystem I use this with
- Lua:
    - Neovim config
- TypeScript / JavaScript (ts_ls + html + css + emmet)
- Rust (rust-analyzer)
- C (clangd + codelldb)
- Kotlin (My current LSP sucks)
- Svelte
- Zig (zls)
- Markdown (marksman)
- SQL (sqls)
# References
Beauty neovim configs from scratch: 
- [config1](https://github.com/Nguyen-Hoang-Nam/nvim-dotfiles-kitty)
- [config1](https://github.com/caarlos0/dotfiles)
