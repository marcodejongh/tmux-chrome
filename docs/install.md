# Guided installation

Clone the repository and start the installer in a terminal:

```sh
git clone https://github.com/marcodejongh/tmux-chrome.git
cd tmux-chrome
./scripts/install
```

There are no feature or apply flags to keep in sync. The installer explains
and records the choices during one four-step conversation. Pressing Enter
accepts the recommendation to install all applicable integrations; a custom
choice opens individual prompts.

## Step 1: Check and install prerequisites

The installer reports whether each requirement is ready and explains why it is
needed:

- **chezmoi** renders a safe preview and applies only the reviewed targets.
- **tmux 3.4 or newer** provides tabs, panes, restore behavior, and foreground
  server mode for the macOS service.
- **Alacritty** translates familiar desktop shortcuts into tmux commands.
- **fzf** powers searchable command palettes and pane navigation.
- **Git** obtains updates and tmux plugins.
- **Python 3** runs the portable helper programs.
- **MesloLGS NF** renders the symbols and status icons selected by the
  Alacritty configuration.

If anything is missing, the installer lists the exact items and asks
`Install the missing prerequisites now? [Y/n]`. This is the only step that can
modify system packages before the chezmoi preview:

- On macOS, Homebrew installs the formulae and casks. If Homebrew itself is
  absent, the script downloads and runs Homebrew's official installer first.
- On Linux, the script supports apt, dnf, pacman, and zypper. It uses the
  detected manager for system packages, the official chezmoi installer for a
  user-local binary when necessary, and the Nerd Fonts release for a
  user-local MesloLGS NF installation.

The script may ask for a sudo password on Linux. It verifies every requirement
again after installation and stops before configuration if tmux is still older
than 3.4 or a distribution does not provide Alacritty.

## Step 2: Choose integrations

The recommended choice installs every integration that applies to the current
operating system. Choose no at the recommended-set prompt to opt in to features
individually.

### Host colors

Gives each host a distinct tmux status-bar color. The public configuration has
only a neutral default. Personal mappings belong in the untracked local file
`~/.config/tmux/host-colors.local.conf`:

```text
# hostname       background foreground
example-laptop  colour23   colour252
```

The local file takes precedence over the shareable base configuration.

### Agent pane titles

Installs helpers for Claude Code, Codex, and Rovo pane titles and attention
states. The installer adds `jq` when needed so Claude hooks can be merged into
an existing settings file without replacing unrelated hooks. Each integration
activates when its corresponding agent is present; the installer does not
install the agent products themselves.

### Git worktree helpers

Installs zsh functions for creating grouped bare clones, switching worktrees,
and starting Claude Code or Codex in a fresh detached worktree. It also installs
an existing-clone converter whose default invocation is a non-mutating dry run.
Claude Code and Codex remain optional and are checked only when their respective
commands are used.

The installer adds one marked, idempotent source block to `.zshrc` without
taking ownership of the rest of that file. Read the
[grouped worktree guide](git-worktrees.md) for command syntax and conversion
safety checks.

### macOS main service

Makes launchd own the long-lived `tmux -D -L main` server instead of making it
a child of Alacritty. That ownership avoids the annoying macOS “Terminal is
trying to access …” privacy prompts that can occur when tmux is launched as
part of Alacritty. It also gives each terminal client independent focus over
the same shared windows.

The service uses the project-neutral label
`io.github.tmux-chrome.tmux-main`, resolves the installed tmux path while
rendering the plist, and requires tmux 3.4 or newer. It is offered only on
macOS.

### GitHub PR hints

Makes `#1234` and `owner/repo#1234` clickable in Alacritty on Linux. The
installer adds the GitHub CLI when needed and offers to authenticate it; an
unauthenticated installation remains inactive until `gh auth login` succeeds.

### Remote clipboard

Enables write-only OSC 52 clipboard forwarding on Linux and installs a
`pbcopy` compatibility helper. Remote applications may write to the local
clipboard but cannot read it through Alacritty. Enable this only on remote
hosts you trust.

## Step 3: Review the exact changes

The installer shows the destination, every selected integration, the number of
managed targets, and the complete `chezmoi diff`. Preview state and downloads
live in a temporary directory that is removed on exit.

This checkout is passed to chezmoi as an alternate source with an empty config.
The process does not initialize, replace, or read the user's normal chezmoi
source, and the preview does not write destination files. Back up an existing
`.tmux.conf` or Alacritty configuration before choosing to replace it.

## Step 4: Apply interactively

The final prompt defaults to no:

```text
Apply the previewed configuration now? [y/N]
```

Answering yes runs `chezmoi apply --interactive`, which asks before material
file changes. Answering no leaves all previewed configuration unapplied; any
prerequisite packages explicitly approved in Step 1 remain installed.

## Update

Pull the newest documentation and generated configuration, then run the same
guided review again:

```sh
git pull --ff-only
./scripts/install
```

The installer stores its apply state separately from the user's normal chezmoi
state. If you fork the repository, keep generated configuration unchanged and
put personal values in local files or in your own dotfiles source.
