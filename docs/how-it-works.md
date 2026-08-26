# How synchronization works

The working configuration is maintained in a private chezmoi repository. This
public repository deliberately separates generated configuration from editable
documentation:

```text
private dotfiles main
        │
        ├─ git-filter-repo + privacy checks ──> generated
        │                                         │
        │                                         ├─ merge ──> main
        │                                         │             ▲
        └─ runs on every push to main              └─────────────┘
                                                    public docs
```

## Filtering and privacy boundary

A versioned allowlist selects only the Alacritty/tmux templates, shared key
data, helper programs, plugin declarations, and optional integrations.
`git-filter-repo` then:

- removes every unselected path and empty commit;
- maps author and committer email to the public GitHub noreply address;
- replaces personal hostnames in historical file contents; and
- flattens the mirror packaging directory into a valid chezmoi source.

Commit messages are retained verbatim. Before publication, the workflow checks
the exact output path manifest, scans all history with Gitleaks, rejects private
values in historical blobs, validates every commit identity, and runs the
generated package tests.

## Branch ownership

`generated` is the exact deterministic filter output. Routine synchronization
must fast-forward this branch; a rewritten or divergent history fails instead
of being forced.

`main` contains `generated` plus public-owned documentation and repository
infrastructure. After every source update, automation merges the new generated
tip into `main` and verifies that the two branch trees differ only at:

- `README.md`
- `CONTRIBUTING.md`
- `LICENSE`
- `docs/**`
- `.github/**`

The deploy key is scoped to this repository and is the only automation
credential that can bypass branch rules.

## Pull requests

The required PR check reads only the changed path names. It receives no secrets
and does not execute code from the pull request. Documentation changes pass;
everything else receives instructions for the agent-assisted private-source
backport described in [CONTRIBUTING.md](../CONTRIBUTING.md).
