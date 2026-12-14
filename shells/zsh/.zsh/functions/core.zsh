#!/usr/bin/env zsh

# Add one or more directories to $path (tied to $PATH) without duplicates.
# Usage: zsh_add_path [-p|--prepend | -a|--append] [-m|--move] [-f|--force] [--] <dir>...
zsh_add_path() {
    emulate -L zsh
    typeset -gU path

    local mode="prepend"
    local move=0
    local force=0
    local -a dirs=()

    while (($# > 0)); do
        case "$1" in
            -a | --append) mode="append" ;;
            -p | --prepend) mode="prepend" ;;
            -m | --move) move=1 ;;
            -f | --force) force=1 ;;
            --)
                shift
                dirs+=("$@")
                break
                ;;
            -*)
                print -u2 "zsh_add_path: unknown option '$1'"
                return 1
                ;;
            *) dirs+=("$1") ;;
        esac
        shift
    done

    local -aU valid_dirs=()
    local d
    for d in "${dirs[@]}"; do
        # Skip empty arguments because ${d:a} on "" would expand to $PWD.
        [[ -z "$d" ]] && continue
        # Normalize to an absolute path and strip trailing slashes without following symlinks
        # so shims (e.g. pyenv, Homebrew) keep their expected paths.
        d="${d:a}"
        if ((force)) || [[ -d "$d" ]]; then
            valid_dirs+=("$d")
        fi
    done

    ((${#valid_dirs} == 0)) && return 0

    local -a target_dirs=()
    if ((move)); then
        # Remove matching entries from $path first so prepend/append actually changes precedence.
        path=("${(@)path:|valid_dirs}")
        target_dirs=("${valid_dirs[@]}")
    else
        # Preserve existing positions by keeping only directories not already in $path.
        target_dirs=("${(@)valid_dirs:|path}")
        ((${#target_dirs} == 0)) && return 0
    fi

    if [[ "$mode" == "append" ]]; then
        path+=("${target_dirs[@]}")
    else
        path=("${target_dirs[@]}" "${path[@]}")
    fi
}
