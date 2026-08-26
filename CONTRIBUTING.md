# Contributing

Thanks for helping make tmux easier to approach.

## Documentation changes

Pull requests may directly change only:

- `README.md`
- `CONTRIBUTING.md`
- `docs/**`

The required `docs-only` check enforces that boundary. Keep examples usable on
both macOS and Linux, and call out platform-specific behavior explicitly.

## Configuration and helper changes

Configuration proposals are welcome, but generated files cannot be merged
directly in this repository. Open the PR with the proposed diff and explain the
behavior or shortcut being improved. The ownership check will fail by design.

A maintainer agent will:

1. Review the proposal and apply it to the private chezmoi source.
2. Run the rendering, tmux, Alacritty, privacy, and history tests.
3. Credit the contributor with a `Co-authored-by` trailer.
4. Let the source workflow publish the generated commit here.
5. Close the original PR with a link to the published change.

Do not add credentials, machine names, absolute home paths, or other personal
configuration to a proposal.
