# Grouped Git worktree helpers.
#
# Supported layouts:
#   conventional clone:  ../repo/.git plus sibling worktrees
#   grouped clone:       ../repo/.bare plus repo/main and sibling worktrees

_git_worktree_resolve_repository() {
    local top_level common_dir

    if top_level=$(command git rev-parse --show-toplevel 2>/dev/null); then
        common_dir=$(command git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || return 1
        _git_worktree_git_dir="$common_dir"
        if [[ "${common_dir:t}" == ".bare" ]]; then
            _git_worktree_group="${common_dir:h}"
        else
            _git_worktree_group="${top_level:h}"
        fi
        return 0
    fi

    if [[ -d "$PWD/.bare" ]] &&
        [[ "$(command git --git-dir="$PWD/.bare" rev-parse --is-bare-repository 2>/dev/null)" == "true" ]]; then
        _git_worktree_git_dir="${PWD:A}/.bare"
        _git_worktree_group="${PWD:A}"
        return 0
    fi

    echo "not inside a git worktree or a directory containing .bare" >&2
    return 1
}

_git_worktree_git() {
    command git --git-dir="$_git_worktree_git_dir" "$@"
}

_git_worktree_default_branch() {
    local ref branch

    ref=$(_git_worktree_git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
    branch="${ref#origin/}"
    if [[ -n "$branch" && "$branch" != "$ref" ]]; then
        printf '%s\n' "$branch"
        return 0
    fi

    if [[ "${_git_worktree_git_dir:t}" == ".bare" ]]; then
        ref=$(_git_worktree_git symbolic-ref --quiet --short HEAD 2>/dev/null)
        branch="${ref#refs/heads/}"
        if [[ -n "$branch" ]]; then
            printf '%s\n' "$branch"
            return 0
        fi
    fi

    if _git_worktree_git show-ref --verify --quiet refs/remotes/origin/main ||
        _git_worktree_git show-ref --verify --quiet refs/heads/main; then
        printf 'main\n'
    elif _git_worktree_git show-ref --verify --quiet refs/remotes/origin/master ||
        _git_worktree_git show-ref --verify --quiet refs/heads/master; then
        printf 'master\n'
    else
        echo "couldn't determine the remote default branch" >&2
        return 1
    fi
}

_git_worktree_validate_name() {
    local name="$1"
    local usage="$2"

    if [[ -z "$name" || "$name" == */* || "$name" == "." || "$name" == ".." || "$name" == *$'\n'* ]]; then
        echo "$usage (name only, no slashes)" >&2
        return 2
    fi
}

gwn() {
    if (( $# > 1 )); then
        echo "usage: gwn [worktree-name]" >&2
        return 2
    fi

    local name="${1:-wt-$(date +%Y%m%d-%H%M%S)}"
    local target branch main_sha source_sparse_enabled source_sparse_cone source_sparse_index source_sparse_patterns
    local -a sparse_checkout_set_args

    _git_worktree_validate_name "$name" "usage: gwn [worktree-name]" || return
    _git_worktree_resolve_repository || return 1

    source_sparse_enabled=false
    if [[ "$(command git config --bool core.sparseCheckout 2>/dev/null)" == "true" ]]; then
        source_sparse_enabled=true
        source_sparse_cone=$(command git config --bool core.sparseCheckoutCone 2>/dev/null)
        source_sparse_index=$(command git config --bool index.sparse 2>/dev/null)
        source_sparse_patterns=$(command git sparse-checkout list) || {
            echo "couldn't read the current worktree's sparse-checkout patterns" >&2
            return 1
        }
    fi

    target="$_git_worktree_group/$name"
    if [[ -e "$target" ]]; then
        echo "worktree path already exists: $target" >&2
        return 1
    fi

    branch=$(_git_worktree_default_branch) || return 1
    _git_worktree_git fetch origin "+refs/heads/${branch}:refs/remotes/origin/${branch}" || return 1
    main_sha=$(_git_worktree_git rev-parse --verify "refs/remotes/origin/${branch}^{commit}") || return 1

    if [[ "$source_sparse_enabled" == "true" ]]; then
        _git_worktree_git worktree add --no-checkout --detach "$target" "$main_sha" || return 1

        sparse_checkout_set_args=(--stdin)
        if [[ "$source_sparse_cone" == "true" ]]; then
            sparse_checkout_set_args=(--cone "${sparse_checkout_set_args[@]}")
        else
            sparse_checkout_set_args=(--no-cone "${sparse_checkout_set_args[@]}")
        fi
        if [[ "$source_sparse_index" == "true" ]]; then
            sparse_checkout_set_args=(--sparse-index "${sparse_checkout_set_args[@]}")
        else
            sparse_checkout_set_args=(--no-sparse-index "${sparse_checkout_set_args[@]}")
        fi

        if ! print -r -- "$source_sparse_patterns" |
            command git -C "$target" sparse-checkout set "${sparse_checkout_set_args[@]}"; then
            echo "couldn't apply sparse-checkout patterns to $target" >&2
            return 1
        fi
        command git -C "$target" checkout --detach "$main_sha" || return 1
    else
        _git_worktree_git worktree add --detach "$target" "$main_sha" || return 1
    fi

    builtin cd -- "$target" || return 1
}

gwnc() {
    if (( $# > 1 )); then
        echo "usage: gwnc [worktree-name]" >&2
        return 2
    fi
    if ! command -v claude >/dev/null 2>&1; then
        echo "claude is required for gwnc" >&2
        return 1
    fi

    gwn "${1:-}" && command claude
}

gwnx() {
    if (( $# > 1 )); then
        echo "usage: gwnx [worktree-name]" >&2
        return 2
    fi
    if ! command -v codex >/dev/null 2>&1; then
        echo "codex is required for gwnx" >&2
        return 1
    fi

    gwn "${1:-}" && command codex
}

gWs() {
    if (( $# != 0 )); then
        echo "usage: gWs" >&2
        return 2
    fi
    if ! command -v fzf >/dev/null 2>&1; then
        echo "fzf is required for gWs" >&2
        return 1
    fi

    _git_worktree_resolve_repository || return 1

    local selection target
    selection=$(
        _git_worktree_git worktree list --porcelain |
            awk '
                function emit() {
                    if (path != "" && !is_bare) {
                        label = branch == "" ? "detached" : branch
                        sub(/^refs\/heads\//, "", label)
                        print path "\t" label
                    }
                    path = ""
                    branch = ""
                    is_bare = 0
                }
                /^worktree / { emit(); path = substr($0, 10); next }
                /^branch / { branch = substr($0, 8); next }
                /^bare$/ { is_bare = 1; next }
                /^$/ { emit() }
                END { emit() }
            ' |
            fzf --delimiter=$'\t' --with-nth=1,2 --prompt='worktree> '
    ) || return 0

    [[ -n "$selection" ]] || return 0
    target="${selection%%$'\t'*}"
    builtin cd -- "$target"
}

gwclone() {
    if (( $# < 1 || $# > 2 )); then
        echo "usage: gwclone <repository-url> [group-directory]" >&2
        return 2
    fi

    local repository="$1"
    local source_name destination parent leaf temporary bare_dir default_branch

    source_name="${repository%/}"
    source_name="${source_name:t}"
    source_name="${source_name##*:}"
    source_name="${source_name%.git}"
    if [[ -z "$source_name" || "$source_name" == "." || "$source_name" == ".." ]]; then
        echo "couldn't derive a directory name; pass one explicitly" >&2
        return 2
    fi

    destination="${2:-$source_name}"
    destination="${destination:A}"
    parent="${destination:h}"
    leaf="${destination:t}"

    if [[ -e "$destination" ]]; then
        echo "clone destination already exists: $destination" >&2
        return 1
    fi
    if [[ ! -d "$parent" ]]; then
        echo "clone destination parent does not exist: $parent" >&2
        return 1
    fi

    temporary=$(mktemp -d "$parent/.${leaf}.gwclone.XXXXXX") || return 1
    bare_dir="$temporary/.bare"

    if ! command git clone --bare --single-branch "$repository" "$bare_dir"; then
        command rm -rf -- "$temporary"
        return 1
    fi

    default_branch=$(command git --git-dir="$bare_dir" symbolic-ref --quiet --short HEAD 2>/dev/null)
    default_branch="${default_branch#refs/heads/}"
    if [[ -z "$default_branch" ]] ||
        ! command git --git-dir="$bare_dir" rev-parse --verify "refs/heads/$default_branch^{commit}" >/dev/null 2>&1; then
        echo "the repository has no usable default branch" >&2
        command rm -rf -- "$temporary"
        return 1
    fi

    command git --git-dir="$bare_dir" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*' || {
        command rm -rf -- "$temporary"
        return 1
    }
    command git --git-dir="$bare_dir" fetch origin || {
        command rm -rf -- "$temporary"
        return 1
    }
    command git --git-dir="$bare_dir" symbolic-ref refs/remotes/origin/HEAD "refs/remotes/origin/$default_branch" || {
        command rm -rf -- "$temporary"
        return 1
    }
    command git --git-dir="$bare_dir" branch --set-upstream-to="origin/$default_branch" "$default_branch" || {
        command rm -rf -- "$temporary"
        return 1
    }

    command mv -- "$temporary" "$destination" || return 1
    bare_dir="$destination/.bare"
    if ! command git --git-dir="$bare_dir" worktree add "$destination/$default_branch" "$default_branch"; then
        echo "the bare clone is intact at $bare_dir; repair the primary worktree manually" >&2
        return 1
    fi

    builtin cd -- "$destination/$default_branch" || return 1
}

gwreshape() {
    if (( $# > 1 )) || [[ -n "$1" && "$1" != "--apply" ]]; then
        echo "usage: gwreshape [--apply]" >&2
        return 2
    fi

    local reshape_command="$HOME/bin/git-worktree-reshape"
    if [[ ! -x "$reshape_command" ]]; then
        echo "git-worktree-reshape is not installed at $reshape_command" >&2
        return 1
    fi

    local repo_root default_branch
    repo_root=$(command git rev-parse --show-toplevel 2>/dev/null) || {
        echo "run gwreshape from the primary checkout of a conventional clone" >&2
        return 1
    }
    _git_worktree_resolve_repository || return 1
    default_branch=$(_git_worktree_default_branch) || return 1

    command "$reshape_command" "$@" || return
    if [[ "$1" == "--apply" ]]; then
        builtin cd -- "$repo_root/$default_branch" || return 1
    fi
}
