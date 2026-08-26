# Grouped Git worktrees

The optional zsh integration keeps each repository and all of its worktrees in
one directory:

```text
boardsesh/
├── .bare/
├── main/
├── feature-one/
└── review-123/
```

`.bare` owns the shared Git objects, refs, and configuration. Every checked-out
branch or detached task lives beside it, so the outer directory is a natural
project boundary rather than a worktree itself.

## Create a grouped clone

```sh
gwclone git@github.com:owner/boardsesh.git
```

The directory name is derived from the repository URL. Pass a second argument
to choose it explicitly:

```sh
gwclone git@github.com:owner/boardsesh.git boardsesh-local
```

`gwclone` creates `.bare`, configures normal `origin/*` remote-tracking refs,
checks out the remote's actual default branch, and changes into that worktree.
Repositories whose default is `master`, `trunk`, or another name use that name
instead of assuming `main`.

## Create and switch worktrees

```sh
gwn experiment       # detached from the newest origin default branch
gwnc fix-login       # create the worktree, enter it, and start Claude Code
gwnx fix-login       # create the worktree, enter it, and start Codex
gWs                  # choose any registered worktree with fzf
```

Omit the name from `gwn`, `gwnc`, or `gwnx` to generate a timestamped name.
The creation commands work from any checkout in the repository or from the
outer grouping directory. Agent commands verify that the requested agent is
installed before creating anything.

New task worktrees are deliberately detached. This avoids accumulating local
branches for short-lived agent runs and lets the task create a suitably named
branch only when it needs one.

## Reshape an existing clone

Run the preview from the primary checkout of a conventional clone:

```sh
gwreshape
```

The preview lists the `.git` relocation, the new default-branch worktree, and
every linked worktree move. It does not change the repository. Apply exactly
that conversion with:

```sh
gwreshape --apply
```

The converter moves the existing Git directory rather than recloning, so local
objects, refs, configuration, ignored files, and linked-worktree changes remain
local. Sibling worktrees move under the repository directory without changing
their directory names. Nested agent worktrees move with the primary checkout.

Conversion is intentionally conservative. Before any move it requires:

- the command is running in the conventional primary clone, not a linked or
  already-grouped worktree;
- the primary checkout is clean, including untracked files, and is on the
  remote default branch;
- linked worktrees exist, are readable, unlocked, and not marked prunable;
- no initialized submodule or destination collision would make a move unsafe.

Dirty linked worktrees are accepted and their exact status is verified after
the move. If a conversion step fails, the command reverses completed moves and
repairs Git's worktree links. It never deletes a branch or worktree.
