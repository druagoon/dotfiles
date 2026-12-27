if [[ -z "${TAPLO_CONFIG:-}" && -f "${HOME}/.config/taplo/taplo.toml" ]]; then
    export TAPLO_CONFIG="${HOME}/.config/taplo/taplo.toml"
fi
