shellproxy() {
    case "${1:-}" in
        "show")
            printf 'http_proxy=%s\n' "${http_proxy:-}"
            printf 'https_proxy=%s\n' "${https_proxy:-}"
            printf 'all_proxy=%s\n' "${all_proxy:-}"
            printf 'no_proxy=%s\n' "${no_proxy:-}"
            printf 'HTTP_PROXY=%s\n' "${HTTP_PROXY:-}"
            printf 'HTTPS_PROXY=%s\n' "${HTTPS_PROXY:-}"
            printf 'ALL_PROXY=%s\n' "${ALL_PROXY:-}"
            printf 'NO_PROXY=%s\n' "${NO_PROXY:-}"
            ;;
        "enable")
            local host="${LAZYDOT_PROXY_HOST:-127.0.0.1}"
            local port="${LAZYDOT_PROXY_PORT:-7890}"
            local proxy_url="http://${host}:${port}"
            local no_proxy_val="${LAZYDOT_NO_PROXY:-127.0.0.1,::1,localhost,.local,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12}"

            export http_proxy="$proxy_url"
            export https_proxy="$proxy_url"
            export no_proxy="$no_proxy_val"
            export HTTP_PROXY="$proxy_url"
            export HTTPS_PROXY="$proxy_url"
            export NO_PROXY="$no_proxy_val"
            ;;
        "disable")
            unset http_proxy https_proxy no_proxy all_proxy \
                HTTP_PROXY HTTPS_PROXY NO_PROXY ALL_PROXY
            ;;
        *)
            printf 'Usage: shellproxy [show|enable|disable]\n' >&2
            return 1
            ;;
    esac
}

# Auto-enable proxy on startup only when no proxy is configured and the local proxy port is reachable.
() {
    if [[ -n ${http_proxy:-} || -n ${https_proxy:-} || -n ${all_proxy:-} || -n ${HTTP_PROXY:-} || -n ${HTTPS_PROXY:-} || -n ${ALL_PROXY:-} ]]; then
        return 0
    fi

    local host="${LAZYDOT_PROXY_HOST:-127.0.0.1}"
    local port="${LAZYDOT_PROXY_PORT:-7890}"
    if (( $+commands[nc] )) && nc -z -w 1 "${host}" "${port}" >/dev/null 2>&1; then
        shellproxy enable
    fi
}
