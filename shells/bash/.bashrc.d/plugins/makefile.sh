# shellcheck shell=bash

_lazydot_make_completion() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local targets
    targets="$(
        make -qp 2>/dev/null \
            | sed -n -E 's/^([^.#[:space:]][^:=]*)(:|:[[:space:]]+.*)$/\1/p' \
            | grep -v '/' \
            | grep -v '^%' \
            | sort -u
    )"
    # shellcheck disable=SC2207
    COMPREPLY=($(compgen -W "${targets}" -- "${cur}"))
}

__init_makefile_completion() {
    complete -F _lazydot_make_completion make
}

__init_makefile() {
    __init_makefile_completion
}

__init_makefile
