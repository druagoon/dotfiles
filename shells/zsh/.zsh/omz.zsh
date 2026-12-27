#!/usr/bin/env zsh

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

typeset -gU fpath
fpath=("$HOME/.zsh/functions" "${fpath[@]}")
autoload -Uz zsh_add_path
source "$HOME/.zsh/omz-pre-load.zsh"
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
fi
source "$HOME/.zsh/omz-post-load.zsh"
