# Installation and optional features

## Requirements

- chezmoi
- tmux 3.4 or newer
- Alacritty
- fzf
- Git
- Python 3
- `MesloLGS NF` (Meslo Nerd Font)

`jq`, the GitHub CLI, Claude Code, Codex, and Rovo are needed only by the
integrations that use them.

## Preview first

Clone the repository and run the installer without `--apply`:

```sh
git clone https://github.com/marcodejongh/tmux-chrome.git
cd tmux-chrome
./scripts/install
```

The preview uses `chezmoi diff`. It does not change the destination or replace
your normal chezmoi source. Back up an existing `.tmux.conf` or Alacritty
configuration before deciding to replace it.

Apply interactively after reviewing the diff:

```sh
./scripts/install --apply
```

## Optional features

Pass `--enable FEATURE` more than once to combine features. Preview and apply
with the same feature arguments.

### `host-colors`

Enables a different tmux status-bar color per host. The public configuration
contains only a neutral default. Put local mappings in
`~/.config/tmux/host-colors.local.conf`:

```text
# hostname       background foreground
example-laptop  colour23   colour252
```

The local file takes precedence over the shareable base configuration.

### `agent-titles`

Installs helpers for Claude Code, Codex, and Rovo pane titles and attention
states. Claude hooks are merged into an existing settings file without
replacing unrelated hooks. The corresponding agent and `jq` must already be
available for its integration to activate.

### `mac-main-service`

Installs the macOS launchd service that supervises `tmux -D -L main`, plus an
attach helper that gives each terminal client independent focus over shared
windows. This requires tmux 3.4 or newer and is ignored on Linux.

### `github-pr-hints`

Adds an Alacritty hint for `#1234` and `owner/repo#1234` references on Linux.
It requires the GitHub CLI and an authenticated GitHub session.

### `remote-clipboard`

Enables write-only OSC 52 clipboard forwarding on Linux and installs a
`pbcopy` compatibility helper. Remote applications may write to the local
clipboard but cannot read it through Alacritty. It remains disabled by default.

## Update

Pull documentation and generated updates, preview with the same flags used for
installation, then apply:

```sh
git pull --ff-only
./scripts/install --enable host-colors
./scripts/install --enable host-colors --apply
```

If you fork the repository, keep generated configuration unchanged and place
personal values in local files or your own dotfiles source.
