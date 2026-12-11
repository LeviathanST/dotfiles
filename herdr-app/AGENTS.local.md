# This setup

Notes on this machine's Herdr app home, for agents. Herdr never writes this
file. Written 2026-12-08.

## Look

- Theme `tokyo-night` (`themes/tokyo-night.json`), ported from the old TUI's
  `[theme] name`. Background `#1a1b26`, selection `#33467c` (the TUI's
  `active_row_bg`). `settings.json` sets `"theme": "tokyo-night"` and
  `appearance: "dark"`.
- Zoom 1.3.

## Layout

- `layouts/mine.json` is active. It is the personal copy, cloned from `main`
  v0.1.20. Do not edit `layouts/main.json`, `terminals.json` or `win98.json`:
  Herdr restores them on start.
- `mine` adds one node: `id: attention`, a `block` for mod `attention`, inside
  `work-bottom` (an 8 px row that was already empty). It exists so that mod has
  a shown copy and can receive a key. See Keys.
- `mine` replaces the sidebar's three shipped blocks (`sheet-side` top, spaces,
  agents, footer) with one: `id: tree`, mod `tree`. Behaviour, scope and the
  checks live in `docs/sidebar.md`; see `docs/index.md` for the docs map.

## Keys

`keys.json` is entirely ours now: once edited, upstream defaults are no longer
merged in, so compare against a release's defaults by hand.

- Tabs: `ctrl-shift-h` / `ctrl-shift-l`, matching `~/.config/ghostty/config:12-13`.
- Agents: `ctrl-shift-j` / `ctrl-shift-k`.
- Panes: `alt-arrows`. Swap: `alt-shift-hjkl`. `alt-hjkl` is deliberately unbound.
- Picker: `ctrl-shift-g` (moved off `ctrl-shift-k`). Layout switch: `ctrl-shift-m`.
- Rename: `alt-r` renames the tab (`f2` still does). `shift-f2` renames the space.
- `alt-n` is in the `global` section: jump to the next agent that is `blocked`
  or `done`, in the agents list order, wrapping, never the agent you are on.
  It is in `global`, not `mod:attention`, because a `mod:<name>` section only
  applies while that mod has the keyboard, and this mod has no view. A key that
  a headless mod must hear belongs in `global`.
  When no other agent needs you it shows a toast, so the key is never silent.
  Needs the `mine` layout dock; without it the key has nothing to reach.

## Mods

- `mods/attention` is ours: `main.js` renders nothing and waits on
  `nextCommand()` for `next` / `prev`, then runs `agent.focus`.
  `mod.json` adds a palette entry, "Jump to the next agent needing you", as a
  fallback path for the same command.
- `mods/tree` is ours: the sidebar. Spaces are root rows, their agents one level
  under them, row colour is the agent's status. Spec and checks: `docs/sidebar.md`.
- `mods/tabbar` is ours (cloned from `sheet-tabs`): the tab bar without the Files
  and Changes buttons, plus `nextCommand` for `files` and `changes`. `alt-f` opens
  `mods/nvimfiles` as a dialog at the pane's `pwd`; `alt-c` toggles the changes
  panel. `mods/nvimfiles` is ours (cloned from `files`): the tree navigates with
  `hjkl` and opens the file in `nvim` on Enter. Spec: `docs/tabs.md`.
- Both clones lost their source files after an app restart on 2026-12-09: only the
  generated `gpui-kit.d.ts` and `jsconfig.json` were left, `git status` showed every
  source file deleted. They were restored from commit 6948281 and their `mod.json`
  no longer carries `cloned_from`; after `herdr-app do app.restart` the files stayed.
  If a clone loses `main.js` again, look here first.
- `mods/pixel-toast` is ours (cloned from `toast`): notifications as a pixel grid
  with a snake frame, set on the layout root as `"toast": "pixel-toast"`.
  Square corners: a mod cannot clip a chamfer. Spec: `docs/toast.md`.
- `pixel-toast` mutes agent events only: a notification whose `action.name` is
  `agent.focus` closes at once; updates, failures and logins still show. Point
  the layout root's `"toast"` at `mods/quiet-toast` to mute everything.
- Every other folder in `mods/` is Herdr's and is replaced on start. Clone with
  `mod.clone` before changing one.

## Programs

- opencode resume sau reboot: `~/.local/bin/oc` gửi OSC 7577 (argv `oc --continue`)
  rồi `exec opencode`. `~/.config/fish/functions/opencode.fish` và `programs.json`
  (`opencode.run`) cùng trỏ về `oc`, nên cả gõ `opencode` lẫn nút + đều qua wrapper.
  `--continue` là session `updated` gần nhất trong cwd, không khớp chính xác khi
  nhiều tab opencode cùng một thư mục. Gỡ: xóa `oc`, `programs.json`, `opencode.fish`.

## Backups

`keys.json.bak-2026-12-08*`, `settings.json.bak-2026-12-08` and
`layouts/main.json.bak-2026-12-08` are pre-change copies. Git ignores them.

## The retired TUI

`herdr` 0.9.5 (`~/.local/bin/herdr`) is the terminal TUI this app replaces. It is
no longer used. Its home `~/.config/herdr` and its state `~/.local/state/herdr`
were archived to `~/backups/herdr-tui-2026-12-09.tar.gz` (826 entries, 18 MB) and
deleted on 2026-12-09 after its server and plugins were stopped. Do not recreate
them. The binary is still installed and does nothing on its own.

`config.toml` there had plugin actions (reviewr, herdr-radar, attention), `ui.*`
look settings, sidebar row specs and `onboarding`. The app never read that file,
and none of those have an equivalent here.
