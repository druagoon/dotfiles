# Remove superseded patch versions of uv-managed Python, keeping the latest per minor/variant/platform
uv_prune_python() {
    if ! (( $+commands[uv] && $+commands[jq] )); then
        print -u2 "uv_prune_python: requires both 'uv' and 'jq'"
        return 1
    fi

    local json keys key
    json="$(uv python list --managed-python --only-installed --output-format json)" || return $?
    keys="$(printf '%s\n' "${json}" | jq -r '
        unique_by(.key)
        | group_by([.implementation, .variant, .os, .arch, .libc, .version_parts.major, .version_parts.minor])[]
        | sort_by([
            .version_parts.patch,
            (.version == "\(.version_parts.major).\(.version_parts.minor).\(.version_parts.patch)"),
            .version
          ])
        | .[:-1][].key
    ')" || return $?

    [[ -n "${keys}" ]] || return 0

    while IFS= read -r key; do
        [[ -n "${key}" ]] || continue
        uv python uninstall "${key}"
    done <<<"${keys}"
}
