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
            local addr="${DOT_PROXY_ADDR:-127.0.0.1:7890}"
            local host="" port=""
            if [[ $addr == \[?*\]:* ]]; then
                host="${addr%:*}"
                host="${host#\[}"
                host="${host%\]}"
                port="${addr##*:}"
                case "$host" in
                    "" | *'['* | *']'* | *'/'* | *[[:space:]]*) host="" ;;
                esac
            elif [[ $addr == *:* ]]; then
                host="${addr%:*}"
                port="${addr##*:}"
                case "$host" in
                    "" | *':'* | *'['* | *']'* | *'/'* | *[[:space:]]*) host="" ;;
                esac
            fi
            if [[ -z $host || ! $port =~ ^[1-9][0-9]{0,4}$ ]] || ((port > 65535)); then
                printf "shellproxy: invalid DOT_PROXY_ADDR '%s'. Expected host:port or [ipv6]:port.\n" "$addr" >&2
                return 1
            fi

            local proxy_url="http://$addr"
            local no_proxy_val="${DOT_NO_PROXY:-127.0.0.1,::1,localhost,.local,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12}"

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

    local addr="${DOT_PROXY_ADDR-127.0.0.1:7890}"
    [[ -z $addr ]] && return 0

    local host="" port=""
    if [[ $addr == \[?*\]:* ]]; then
        host="${addr%:*}"
        host="${host#\[}"
        host="${host%\]}"
        port="${addr##*:}"
        case "$host" in
            "" | *'['* | *']'* | *'/'* | *[[:space:]]*) host="" ;;
        esac
    elif [[ $addr == *:* ]]; then
        host="${addr%:*}"
        port="${addr##*:}"
        case "$host" in
            "" | *':'* | *'['* | *']'* | *'/'* | *[[:space:]]*) host="" ;;
        esac
    fi
    if [[ -z $host || ! $port =~ ^[1-9][0-9]{0,4}$ ]] || ((port > 65535)); then
        return 0
    fi

    if (($+commands[nc])) && nc -z -w 1 "$host" "$port" >/dev/null 2>&1; then
        shellproxy enable
    fi
}
