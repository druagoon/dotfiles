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
    local ip="${r}%{$fg_bold[yellow]%}$(icli ip ps1 2>/dev/null)${r}"
    local cwd="${r}%{$fg[cyan]%}%~${r}"
    local git_status="${r}\$(git_super_status)${r}"
    PROMPT="${ret_status}${now} ${ip} ${host}${nl}${ret_status}${cwd}${git_status}${nl}${ret_status}"
    RPROMPT=""
}
