# Enable dynamic make target completion via `make -nqp` instead of static Makefile parsing.
# Useful when Makefiles generate targets dynamically (e.g., via $(eval ...)),
# at the cost of evaluating $(shell ...) expressions during completion parsing.
# zstyle ':completion:*:make:*:targets' call-command true

() {
    {
        omz_post_load_bashcompinit() {
            # Autoload in https://github.com/ohmyzsh/ohmyzsh/blob/master/lib/completion.zsh
            autoload -Uz +X bashcompinit && bashcompinit
        }

        omz_post_add_user_env_paths() {
            local paths=(
                "${HOME}/.local/bin"
            )
            zsh_add_path "${paths[@]}"
        }

        omz_post_load() {
            # omz_post_load_bashcompinit
            omz_post_add_user_env_paths
        }

        omz_post_load
    } always {
        unfunction \
            omz_post_load_bashcompinit \
            omz_post_add_user_env_paths \
            omz_post_load 2>/dev/null
    }
}
