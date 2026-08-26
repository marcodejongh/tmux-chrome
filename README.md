# tmux-chrome

A Chrome- and VS Code-inspired tmux workflow for Alacritty. Familiar shortcuts
open, close, restore, and switch terminal tabs and panes without requiring new
users to memorize tmux's vocabulary first.

| Familiar concept | tmux name |
|---|---|
| Chrome tab | window |
| VS Code editor group or panel | pane |
| Workspace | session |

> **What is Primary?** It means **Command (⌘)** on macOS and **Super** on
> Linux—the key usually marked with a Windows logo. Alacritty turns these
> shortcuts into private tmux key sequences.

## Highlights

- Primary+T/W/Shift+T opens, closes, and restores tabs or panes.
- Primary+1…9 and Ctrl+Tab switch tabs like a browser.
- Primary+Shift+P opens a searchable command palette.
- Primary+P searches every pane; Primary+Shift+A searches agent panes.
- Closed panes and windows remain restorable for one minute.
- Pane grouping, layouts, zoom, movement, and attention are accessible without
  learning dozens of prefix commands.

See the complete [shortcut guide](docs/shortcuts.md).

## UI preview

| Agent pane switcher | Command palette in context |
|---|---|
| ![Searchable agent pane switcher](docs/images/agent-pane-switcher.jpg) | ![Command palette over a multi-pane tmux workspace](docs/images/command-palette-in-context.jpg) |

| Command palette | Additional command-palette capture |
|---|---|
| ![Searchable command palette](docs/images/command-palette.jpg) | ![Additional command-palette capture](docs/images/ui-screenshot-blank.jpg) |

## Safe installation

```sh
git clone https://github.com/marcodejongh/tmux-chrome.git
cd tmux-chrome
./scripts/install
```

The guided installer explains four steps before doing them:

1. Check and, with permission, install chezmoi, tmux 3.4+, Alacritty,
   fzf, Git, Python 3, and MesloLGS NF.
2. Explain the platform integrations and recommend enabling all of them.
3. Render an isolated chezmoi source and show the complete diff without
   changing configuration.
4. Ask once more before applying the reviewed files interactively.

The installer uses this checkout as an alternate chezmoi source. It does not
replace or initialize your existing dotfiles source. Existing destination
files are never force-overwritten. Prerequisite packages approved in Step 1
are installed before the configuration preview; declining Step 4 leaves the
previewed configuration unapplied.

Read the [guided installation details](docs/install.md) for the package-manager
commands and the explanation shown for every integration.

## Optional integrations

The recommended interactive choice enables every integration available on the
current operating system: host colors, agent pane titles, the macOS main
service, Linux GitHub PR hints, and the Linux remote clipboard. Choosing a
custom install exposes individual yes/no prompts instead. The remote clipboard
allows remote applications to write to the local clipboard through OSC 52, so
the installer includes a security explanation before selection.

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
