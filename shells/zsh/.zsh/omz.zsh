# Path to your oh-my-zsh installation.
export ZSH="${HOME}/.oh-my-zsh"

source "${HOME}/.zsh/functions/core.zsh"
source "${HOME}/.zsh/omz-pre-load.zsh"
if [[ -r "${ZSH}/oh-my-zsh.sh" ]]; then
    source "${ZSH}/oh-my-zsh.sh"
fi
source "${HOME}/.zsh/omz-post-load.zsh"
