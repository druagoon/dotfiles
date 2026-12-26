() {
    local -a plugins=(
        https://github.com/zsh-users/zsh-autosuggestions
        https://github.com/zsh-users/zsh-syntax-highlighting
    )

    local url name plugin_dir
    for url in "${plugins[@]}"; do
        name="${url##*/}"
        plugin_dir="${ZSH_CUSTOM_PLUGINS}/${name}"
        if [[ ! -d "${plugin_dir}" ]]; then
            echo "Install plugin \"${name}\" from \"${url}\""
            git clone "${url}" "${plugin_dir}" && echo
        fi
    done
}
