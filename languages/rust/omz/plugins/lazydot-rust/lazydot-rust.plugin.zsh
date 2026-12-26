() {
    local cargo_env="${HOME}/.cargo/env"
    [[ -f "${cargo_env}" ]] && . "${cargo_env}"
}
