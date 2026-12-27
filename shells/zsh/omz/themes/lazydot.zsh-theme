# Inherited from robbyrussell.zsh-theme
ZSH_THEME_GIT_PROMPT_CACHE="on"

() {
    local nl=$'\n'
    local r="%{${reset_color}%}"
    local ret_status="%(?:%{$fg_bold[green]%}➜ :%{$fg_bold[red]%}➜ )"
    local now="${r}%{$fg_bold[blue]%}%D{%Y/%m/%d %H:%M:%S}${r}"
    local user="${r}%{$fg_bold[magenta]%}%n${r}"
    local at="${r}@${r}"
    local hostname="${r}%{$fg_bold[red]%}%M${r}"
    local host="${user}${at}${hostname}"
    local raw_ip=""
    if (( $+commands[icli] )); then
        raw_ip="$(icli ip ps1 2>/dev/null)"
    fi
    local ip=""
    if [[ -n "${raw_ip}" ]]; then
        ip=" ${r}%{$fg_bold[yellow]%}${raw_ip}${r}"
    fi
    local cwd="${r}%{$fg[cyan]%}%~${r}"
    local git_status="${r}\$( (( \$+functions[git_super_status] )) && git_super_status)${r}"
    PROMPT="${ret_status}${now}${ip} ${host}${nl}${ret_status}${cwd}${git_status}${nl}${ret_status}"
    RPROMPT=""
}
