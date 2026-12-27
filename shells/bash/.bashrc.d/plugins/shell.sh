# shellcheck shell=bash

# alias rm='rm -i'
# alias cp='cp -i'
# alias mv='mv -i'
alias ls='ls --color=auto'
alias lsa='ls -Ah'
alias ll='ls -lh'
alias la='ls -lAh'

alias ldsh='source ~/.bashrc'
alias ldps1='PS1="$(__get_ps1)"'

ppath() {
    local IFS=':' p
    for p in $PATH; do
        printf '%s\n' "${p/#"$HOME"/~}"
    done
}

# https://en.wikipedia.org/wiki/ANSI_escape_code
ansi_color_test() {
    local x i
    for x in {0..8}; do
        for i in {30..37}; do
            echo -ne "\e[${x};${i}m\\\e[${x};${i}m\e[0;37m "
        done
        echo
    done
    echo ""
}

ansi_bg_color_test() {
    local x i a
    for x in {0..8}; do
        for i in {30..37}; do
            for a in {40..47}; do
                echo -ne "\e[${x};${i};${a}m\\\e[${x};${i};${a}m\e[0;37;40m "
            done
            echo
        done
    done
    echo ""
}

__check_cmd() {
    command -v "$1" >/dev/null 2>&1
}

__get_ip_by_ifconfig() {
    ifconfig 2>/dev/null | awk '
        /^[A-Za-z0-9_.:-]+:/ {
            iface = $1
            sub(/:$/, "", iface)
        }
        /^[[:space:]]+inet / {
            ip = $2
            sub(/^addr:/, "", ip)
            if (iface ~ /^(eth|en|em|bond)[0-9]/ && ip != "127.0.0.1") {
                out = (out ? out " " : "") iface "=" ip
            }
        }
        END { print out }
    '
}

__get_ip_by_ip() {
    ip -o -4 addr list 2>/dev/null | grep -v "127.0.0.1" | awk '{print $2 "=" $4}' | cut -d/ -f1 | xargs
}

__get_ip() {
    local ip=""
    if __check_cmd ip; then
        ip="$(__get_ip_by_ip 2>/dev/null)"
    elif __check_cmd ifconfig; then
        ip="$(__get_ip_by_ifconfig 2>/dev/null)"
    fi
    printf '%s\n' "${ip}"
}

__get_ps1_ip() {
    local ip
    ip="$(__get_ip)"
    if [[ -n "${ip}" ]]; then
        printf " %s" "$(print_in_ps1_color "\e[33m" "${ip}")"
    fi
}

__get_ps1_git_status() {
    local name
    name="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
    if [[ -n "${name}" ]]; then
        if [[ -z ${NO_COLOR:-} ]]; then
            printf ' \001\e[32m\002(\001\e[0m\002\001\e[31m\002%s\001\e[0m\002\001\e[32m\002)\001\e[0m\002' "${name}"
        else
            printf ' (%s)' "${name}"
        fi
    fi
}

__get_ps1_os() {
    local ret distrib
    ret="$(uname -sm)"
    if __check_cmd lsb_release; then
        distrib="$(lsb_release -sir 2>/dev/null | xargs)"
        if [[ -n "${distrib}" ]]; then
            ret+=" ${distrib}"
        fi
    fi
    printf '(%s)\n' "${ret}"
}

__get_ps1() {
    local prefix='\$'
    local user hostname at host os ip now cwd git_status
    user="$(print_in_ps1_color "\e[35m" '\u')"
    hostname="$(print_in_ps1_color "\e[31m" '\H')"
    at="$(print_in_ps1_color "\e[34m" '@')"
    host="${user}${at}${hostname}"
    os="$(__get_ps1_os)"
    ip="$(__get_ps1_ip)"
    now="$(print_in_ps1_color "\e[36m" '\D{%Y/%m/%d %H:%M:%S}')"
    cwd="$(print_in_ps1_color "\e[34m" '\w')"
    # shellcheck disable=SC2016
    git_status='$(__get_ps1_git_status)'
    printf '%s %s%s %s %s\n%s %s%s\n%s ' "${prefix}" "${now}" "${ip}" "${host}" "${os}" "${prefix}" "${cwd}" "${git_status}" "${prefix}"
}

__init_shell_env_path() {
    local -a paths=(
        /usr/local/sbin
        /usr/local/bin
        "${HOME}/bin"
        "${HOME}/.local/bin"
    )
    local p
    for p in "${paths[@]}"; do
        if [[ -d "$p" && ":${PATH}:" != *":$p:"* ]]; then
            export PATH="$p:${PATH}"
        fi
    done
}

__init_shell() {
    __init_shell_env_path
}

__init_shell
