# shellcheck shell=bash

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

_lazydot_shellproxy() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    if [[ ${COMP_CWORD} -eq 1 ]]; then
        # shellcheck disable=SC2207
        COMPREPLY=($(compgen -W "show enable disable" -- "${cur}"))
    else
        COMPREPLY=()
    fi
}

complete -F _lazydot_shellproxy shellproxy

# Enable proxy by default on shell startup (disabled on servers by default)
# shellproxy enable
