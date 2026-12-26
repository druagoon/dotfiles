_lazydot_kasetto() {
    local name="${service}" script
    script=$(command "${name}" completions zsh) || return 1
    [[ -n "${script}" ]] || return 1

    eval "${script}" || return 1
    "_${name}" "$@"
}

compdef _lazydot_kasetto kst kasetto
