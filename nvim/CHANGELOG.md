# Changelog
All noteable changes to this project will be
documented in this file

The format changelog is based on [Keep on Changelog](https://keepachangelog.com/en/1.0.0/),
and the format version adheres to [Sematic Versioning](https://semver.org/spec/v2.0.0.html)

# v0.0.0 (In progress)

## Unreleased

### Changed
- Restructured config into `lua/config/` (own code) + `lua/plugins/` (plugin specs)
- LSP servers enabled via `lua/config/lsp/servers.lua`; per-server overrides in `lua/config/lsp/servers/`
- Removed inert `lsp/*.lua` runtimepath configs and the `lua/lang/` registry
- Added html, cssls, emmet_language_server, rust-analyzer to the server list

### Fixed
- nvim-treesitter startup error (dropped legacy `nvim-treesitter.configs` API)
- lua_ls/zls/rust-analyzer/basedpyright settings now actually applied
- lint-on-save autocmd is now wired (was never required)
- options used removed `nvim_treesitter#foldexpr()` / `#indentexpr()` functions
- herdr comment citations are clamped to the lines a buffer still has (`lua/config/herdr-comment-clamp.lua`), so a file that shrank under a comment no longer aborts the send
