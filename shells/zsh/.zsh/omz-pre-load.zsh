### User Configuration ###
# Avoid errors with non-existing files
unsetopt nomatch

# Dotfiles root directory
export DOTFILES_ROOT="${HOME}/.dotfiles"

# Locale && Language
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Preferred editor
export EDITOR="vim"

### Oh My Zsh Configuration ###
# Disable automatic updates
zstyle ':omz:update' mode disabled

# Disable magic functions
DISABLE_MAGIC_FUNCTIONS="true"

# Name of the theme to load
ZSH_THEME="lazydot"

# Zsh custom directory
ZSH_CUSTOM="${ZSH}/custom"

# Zsh custom plugins directory
ZSH_CUSTOM_PLUGINS="${ZSH_CUSTOM}/plugins"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
    brew
    colored-man-pages
    copypath
    cp
    direnv
    docker
    git
    git-flow
    git-prompt
    npm
    wd
)

() {
    {
        omz_pre_is_plugin() {
            local name="${1}"
            [[ -f "${ZSH_CUSTOM_PLUGINS}/${name}/${name}.plugin.zsh" ]]
        }

        omz_pre_load_plugin_consts() {
            local name="${1}"
            local file="${ZSH_CUSTOM_PLUGINS}/${name}/consts.zsh"
            [[ -f "${file}" ]] && source "${file}"
        }

        # Load custom plugins if exists.
        omz_pre_load_plugins() {
            # Required lazydot plugins
            local required_plugins=(
                lazydot-shell
                lazydot-shellproxy
                lazydot-go
                lazydot-rust
            )
            local name plg
            for name in "${required_plugins[@]}"; do
                if omz_pre_is_plugin "${name}"; then
                    plugins+=("${name}")
                fi
                omz_pre_load_plugin_consts "${name}"
            done

            # Collect other lazydot plugins
            for plg in "${ZSH_CUSTOM_PLUGINS}"/lazydot-*(N); do
                if [[ -d "${plg}" ]]; then
                    name="${plg##*/}"
                    if [[ ! " ${required_plugins[*]} " == *" ${name} "* ]]; then
                        if omz_pre_is_plugin "${name}"; then
                            plugins+=("${name}")
                        fi
                        omz_pre_load_plugin_consts "${name}"
                    fi
                fi
            done

            # Third-party plugins
            local third_party_plugins=(
                zsh-autosuggestions
                zsh-syntax-highlighting
            )
            for name in "${third_party_plugins[@]}"; do
                if omz_pre_is_plugin "${name}"; then
                    plugins+=("${name}")
                fi
            done
        }

        omz_pre_add_sys_env_paths() {
            local paths=(
                /usr/local/sbin
                /usr/local/bin
            )
            zsh_add_path "${paths[@]}"
        }

        omz_pre_load() {
            omz_pre_add_sys_env_paths
            omz_pre_load_plugins
        }

        omz_pre_load
    } always {
        unfunction \
            omz_pre_is_plugin \
            omz_pre_load_plugin_consts \
            omz_pre_load_plugins \
            omz_pre_add_sys_env_paths \
            omz_pre_load 2>/dev/null
    }
}
