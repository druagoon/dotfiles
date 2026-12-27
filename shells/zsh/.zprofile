# Initialize Homebrew and user toolchains for login shells (including non-interactive login shells)
() {
    if (( ! $+commands[brew] )); then
        local brew_bin=""
        if [[ -x /opt/homebrew/bin/brew ]]; then
            brew_bin=/opt/homebrew/bin/brew
        elif [[ -x /usr/local/bin/brew ]]; then
            brew_bin=/usr/local/bin/brew
        fi
        [[ -n "$brew_bin" ]] && eval "$("$brew_bin" shellenv)"
    fi

    typeset -gU fpath
    fpath=("$HOME/.zsh/functions" "${fpath[@]}")
    autoload -Uz zsh_add_path

    zsh_add_path -f \
        "$HOME/.local/bin" \
        "${CARGO_HOME:-$HOME/.cargo}/bin" \
        "${GOPATH:-$HOME/.go}/bin"
}
