_dotf_kasetto() {
    local name="${service}" script
    script=$(command "${name}" completions zsh) || return 1
    [[ -n "${script}" ]] || return 1

    eval "${script}" || return 1
    "_${name}" "$@"
}

compdef _dotf_kasetto kst kasetto
