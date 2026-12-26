# Extend oh-my-zsh git-prompt plugin
# https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git-prompt

_lazydot_git_prompt_preexec() {
    case "$2" in
        make* | argc*)
            __EXECUTED_GIT_COMMAND=1
            ;;
    esac
}

autoload -U add-zsh-hook
add-zsh-hook preexec _lazydot_git_prompt_preexec
