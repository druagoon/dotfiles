#!/usr/bin/env zsh

# Enable dynamic make target completion via `make -nqp` instead of static Makefile parsing.
# Useful when Makefiles generate targets dynamically (e.g., via $(eval ...)),
# at the cost of evaluating $(shell ...) expressions during completion parsing.
# zstyle ':completion:*:make:*:targets' call-command true

() {
    {
        omz_post_add_user_env_paths() {
            local paths=(
                "$HOME/.local/bin"
            )
            zsh_add_path "${paths[@]}"
        }

        omz_post_add_user_env_paths
    } always {
        unfunction omz_post_add_user_env_paths 2>/dev/null
    }
}

if [[ "${TERM:-dumb}" != dumb && -z "${STARSHIP_SHELL:-}" ]] && (($+commands[starship])); then
    eval "$(starship init zsh)"
fi
