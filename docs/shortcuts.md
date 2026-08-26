# tmux Chrome / VS Code cheatsheet

> **What is Primary?** It means **Command (⌘)** on macOS and **Super** on
> Linux—the key usually marked with a Windows logo. Alacritty translates these
> shortcuts into private tmux key sequences; the fallback bindings work in
> other terminals.

tmux calls a Chrome-style **tab** a **window**, a VS Code-style panel/editor
group a **pane**, and a workspace a **session**.

## Everyday shortcuts (no prefix)

| Shortcut | Action |
|---|---|
| Primary+Shift+P | Search every action in the command palette |
| Primary+P | Search and switch across all panes |
| Primary+Shift+A | Search agent panes (Claude, Codex, and Rovo) |
| Primary+T | Open a new tab/window in the current pane's directory |
| Primary+W | Close the active pane, or its tab if it is the final pane |
| Primary+Shift+W | Close the entire tab/window and all of its panes |
| Primary+Shift+T | Restore the most recently closed pane or window |
| Primary+1 … Primary+8 | Select tab/window 1 through 8 |
| Primary+9 | Select the last tab/window |
| Primary+Shift+[ / ] | Select the previous / next tab/window |
| Ctrl+Tab / Ctrl+Shift+Tab | Select the next / previous tab/window |
| Ctrl+PageDown / Ctrl+PageUp | Select the next / previous tab/window |
| Ctrl+Shift+Left / Right | Move the active tab/window left / right |
| Ctrl+Backslash | Return to the last used tab/window |
| Primary+Backslash | Split the active pane to the right |
| Primary+Alt+Arrow | Focus the pane in that direction (Option on macOS) |
| Primary+Alt+Backslash | Return to the last used pane |
| Ctrl+Q, then a displayed number | Show pane numbers and select one |
| F11 | Zoom / unzoom the active pane |
| Mouse click | Focus a pane; click a status tab to select its window |

`Ctrl+W` remains available to the shell for deleting the previous word.

## Terminal-independent fallbacks

| Shortcut | Action |
|---|---|
| Ctrl+Alt+P | Open the command palette |
| Ctrl+Alt+G | Select panes from other windows to add to the current window |
| Ctrl+Alt+U | Move the active pane into its own window |
| Alt+W | Search and switch across all panes |
| Alt+H / J / K / L | Focus pane left / down / up / right |
| Alt+Backslash | Return to the last used pane |
| Alt+A | Jump to the next pane with a bell, activity, or agent attention state |
| Ctrl+T | Open a new tab/window |
| Alt+1 … Alt+8 | Select tab/window 1 through 8 |
| Alt+9 | Select the last tab/window |

## Prefix commands

The tmux prefix remains `Ctrl+B` for less frequent operations.

| Shortcut | Action |
|---|---|
| Prefix+g | Select panes from other windows to add to the current window |
| Prefix+! | Move the active pane into its own window |
| Prefix+G | Ungather the session into one pane per window |
| Prefix+\| / Prefix+- | Split right / down |
| Prefix+H / J / K / L | Resize the active pane |
| Prefix+r | Reload the tmux configuration |
| Prefix+d or Prefix+Ctrl+D | Detach this terminal client |
| Prefix+S | Create a named session/workspace |
| Prefix+t | Search live agent panes with a preview |
| Prefix+m / Prefix+M | Turn mouse support on / off |

## Command-palette-only workflows

Primary+Shift+P (or Ctrl+Alt+P) also exposes actions that do not need dedicated
keys:

- Restore any specific unexpired close from the searchable close history.
- Close other tabs, tabs to the right, or other panes. Every close is recorded
  separately for undo.
- Gather or ungather all panes in the current session.
- Move a pane to another window, move it into a new window, or move a window to
  another session.
- Apply tiled, even-horizontal, even-vertical, main-horizontal, or main-vertical
  pane layouts.
- Resize and reorder panes, rename tabs and sessions, synchronize input, switch
  sessions, and reach panes that need attention.
- Enter copy mode, use paste buffers, toggle the mouse/status bar, reload the
  configuration, browse tmux commands and keys, or run an arbitrary tmux
  command.

## One-minute close and restore

Pane and non-final-window closes are recoverable for 60 seconds. Press
Primary+Shift+T repeatedly to restore every still-unexpired item from newest to
oldest, or choose a particular `Reopen:` entry in the command palette. Restored
windows become active, like restored Chrome tabs. `↶ N` appears in the status
bar while `N` items remain recoverable.

Closing the last pane of the final workspace cannot be stashed, so tmux asks
for confirmation instead.

## Source map

- Shortcut definitions: [`.chezmoidata/tmux-keys.yaml`](../.chezmoidata/tmux-keys.yaml)
- tmux bindings: [`dot_tmux.conf.tmpl`](../dot_tmux.conf.tmpl)
- Alacritty translations: [`dot_config/alacritty/alacritty.toml.tmpl`](../dot_config/alacritty/alacritty.toml.tmpl)
- Palette actions: [`bin/executable_tmux-command-palette`](../bin/executable_tmux-command-palette)
- Close/restore implementation: [`bin/executable_tmux-undo-close`](../bin/executable_tmux-undo-close)
