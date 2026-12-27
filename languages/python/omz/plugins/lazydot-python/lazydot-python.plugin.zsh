ldvenv() {
    local activate=""
    local v
    local inner_dirs=(.venv venv)
    for v in "${inner_dirs[@]}"; do
        activate="${v}/bin/activate"
        if [[ -f "${activate}" ]]; then
            . "${activate}"
            return 0
        fi
    done

    local key="${PWD:t}"
    activate="${HOME}/.virtualenvs/${key}/bin/activate"
    if [[ -f "${activate}" ]]; then
        . "${activate}"
        return 0
    fi

    if (( $+commands[conda] )) && [[ -d "${HOME}/.conda/envs/${key}" ]]; then
        conda activate "${key}"
        return $?
    fi

    print -u2 "ldvenv: no virtual environment found for '${key}'"
    return 1
}
