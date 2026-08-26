# tmux-chrome

A Chrome- and VS Code-inspired tmux workflow for Alacritty. Familiar shortcuts
open, close, restore, and switch terminal tabs and panes without requiring new
users to memorize tmux's vocabulary first.

| Familiar concept | tmux name |
|---|---|
| Chrome tab | window |
| VS Code editor group or panel | pane |
| Workspace | session |

On macOS, **Primary** means Command. On Linux, it means Super. Alacritty turns
those shortcuts into private tmux key sequences, while terminal-independent
fallbacks remain available.

## Highlights

- Primary+T/W/Shift+T opens, closes, and restores tabs or panes.
- Primary+1…9 and Ctrl+Tab switch tabs like a browser.
- Primary+Shift+P opens a searchable command palette.
- Primary+P searches every pane; Primary+Shift+A searches agent panes.
- Closed panes and windows remain restorable for one minute.
- Pane grouping, layouts, zoom, movement, and attention are accessible without
  learning dozens of prefix commands.

See the complete [shortcut guide](docs/shortcuts.md).

## Safe installation

Requirements: [chezmoi](https://www.chezmoi.io/), tmux 3.4 or newer,
Alacritty, fzf, Git, Python 3, and the `MesloLGS NF` font.

```sh
git clone https://github.com/marcodejongh/tmux-chrome.git
cd tmux-chrome
./scripts/install
```

That command only previews the changes. Review the diff, then apply
interactively:

```sh
./scripts/install --apply
```

The installer uses this checkout as an alternate chezmoi source. It does not
replace or initialize your existing dotfiles source. Existing destination
files are never force-overwritten.

Read [installation and optional features](docs/install.md) before enabling
machine-specific integrations.

## Optional integrations

The portable Chrome-like workflow is the default. Enable integrations with a
repeatable flag:

```sh
./scripts/install --enable host-colors --enable agent-titles
./scripts/install --enable host-colors --enable agent-titles --apply
```

Available features are `host-colors`, `agent-titles`, `mac-main-service`,
`github-pr-hints`, and `remote-clipboard`. The last option allows remote
applications to write to the local clipboard through OSC 52, so it should be
enabled deliberately.

## Generated configuration, editable documentation

Configuration and helper code are generated from a private chezmoi source and
must not be edited directly here. The exact filtered history lives on the
`generated` branch and is merged into `main`; README and `docs/**` remain
publicly editable.

Documentation pull requests can merge normally. A configuration proposal will
intentionally fail the ownership check; a maintainer agent will backport it to
the private source with contributor attribution, after which automation will
publish the resulting commit. See [how synchronization works](docs/how-it-works.md)
and [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT
