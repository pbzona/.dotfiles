# tmux

Config: `home/.tmux.conf` → `~/.tmux.conf`. Plugins install via `bin/tmux-install-plugins` (TPM).

**Prefix is `Ctrl-Space`** (default `Ctrl-b` is unbound). `prefix` below means `Ctrl-Space`.

## Session persistence

Powered by `tmux-resurrect` + `tmux-continuum`. All sessions on the server are saved
together — there is no per-session save.

| Shortcut | Action |
| --- | --- |
| `prefix` `C-s` | Save all sessions now |
| `prefix` `C-r` | Restore the last saved snapshot |
| `prefix` `r` | Reload `~/.tmux.conf` (not a restore) |

Automatic behavior:

- **Save** — every 15 minutes (`@continuum-save-interval`), driven by the status-right interpolation. Requires the status line to be on.
- **Restore** — automatically on tmux server start (`@continuum-restore on`). Only a real server start triggers it; sourcing `.tmux.conf` does not.

Snapshots live in `~/.local/share/tmux/resurrect/` (`last` symlinks the newest). Old ones are pruned after 30 days, always keeping at least 5 (`@resurrect-delete-backup-after`). They are **not** in `~/.tmux/resurrect/` — that older path is unused here.

### What gets restored

- Sessions, windows, panes, layout, and each pane's working directory.
- Visible pane contents (`@resurrect-capture-pane-contents on`).
- Programs, per `@resurrect-processes`:
  - Configured: `opencode`, `fx`
  - Built-in defaults: `vi vim view nvim emacs man less more tail top htop irssi weechat mutt`
  - Custom list *appends* to the defaults, it does not replace them.

### What does not get restored

- Interactive state: `opencode` opens a fresh TUI (no prior conversation), nvim reopens the file but not unsaved buffers.
- Processes started by absolute path (e.g. `/opt/homebrew/bin/nvim`) — matching is anchored to the command word. Use `"~nvim"` in `@resurrect-processes` if that matters.
- Deliberately excluded: arbitrary `node` / `npm start` processes (port conflicts, restarting servers on every tmux start).

### Testing restore

```bash
tmux kill-server && tmux
```

This kills every attached session, so save your work first.

## Panes

| Shortcut | Action |
| --- | --- |
| `prefix` `-` | Split vertically (keeps current directory) |
| `prefix` `\|` | Split horizontally (keeps current directory) |
| `prefix` `h/j/k/l` | Move left/down/up/right |
| `prefix` `C-M-h/j/k/l` | Move left/down/up/right (for outer-terminal conflicts) |
| `Alt-Left/Down/Up/Right` | Move panes without the prefix |
| `prefix` `C-M-p` | Toggle synchronize-panes |
| `prefix` `z` | Zoom pane (built-in) |
| `prefix` `x` | Kill pane (built-in) |

## Windows and sessions

| Shortcut | Action |
| --- | --- |
| `prefix` `o` | Session switcher (tmux-sessionx, fzf) |
| `prefix` `c` | New window (built-in) |
| `prefix` `n` / `p` | Next / previous window (built-in) |
| `Shift-Left/Right` | Previous / next window without the prefix |
| `prefix` `,` | Rename window (built-in) |
| `prefix` `d` | Detach (built-in) |

Windows are numbered from `1`, and indices renumber when a window closes.

Inside the session switcher:

| Key | Action |
| --- | --- |
| `enter` | Switch to the selection |
| `ctrl-r` | Rename the selected session |
| `alt-bspace` | Kill the selected session |
| `ctrl-w` | Switch to window mode |
| `ctrl-e` | New window from a directory under `$PWD` |
| `ctrl-x` | New window from a directory under `~/.config` |
| `ctrl-f` | New window from a zoxide path |
| `ctrl-t` | Tree mode (preview) |
| `ctrl-b` | Back to the session list |
| `ctrl-u` / `ctrl-d` | Scroll the preview |
| `?` | Toggle preview |

Sessionx needs two things stock macOS does not provide, both handled in this repo:

- `bash` 4+ — `packages/Brewfile` has `brew "bash"`. The plugin uses associative arrays, so macOS `/bin/bash` 3.2 silently corrupts its options (surfaces as `unsupported key: false` from fzf).
- An explicit binding — `sessionx.sh` reads `@sessionx-fzf-builtin-tmux` only at plugin load, so at runtime it always falls back to `fzf-tmux`, which rejects fzf's `--tmux` (fzf >= 0.53) and fails silently. `.tmux.conf` rebinds `prefix o` after the TPM line with `FZF_BUILTIN_TMUX=on` for that invocation only, so nothing leaks into the server environment.

Both are upstream bugs, still open:

- [#165 Some options are ignored](https://github.com/omerxx/tmux-sessionx/issues/165) — the option-propagation bug
- [#163](https://github.com/omerxx/tmux-sessionx/issues/163) — bash 3.2 associative arrays
- [#166 SessionX window flashes and disappears](https://github.com/omerxx/tmux-sessionx/issues/166) — the symptom both bugs produce
- [#118 fzf-tmux superseded by fzf `--tmux`](https://github.com/omerxx/tmux-sessionx/issues/118) — the design-level fix

## Copy mode

Vi-style keys (`mode-keys vi`), `prefix` `[` to enter.

| Key | Action |
| --- | --- |
| `v` | Begin selection |
| `S-v` | Rectangle toggle |
| `y` | Copy to system clipboard and exit (tmux-yank → `pbcopy`) |

## Other

| Shortcut | Action |
| --- | --- |
| `prefix` `r` | Reload config |
| `prefix` `?` | List all live key bindings (built-in) |
| Mouse | Enabled (`mouse on`) |

Vim/Tmux pane movement is unified through `vim-tmux-navigator`, so `Ctrl-h/j/k/l` moves between both.

Herdr is tracked as an optional tmux alternative and mirrors these bindings; see the README.
