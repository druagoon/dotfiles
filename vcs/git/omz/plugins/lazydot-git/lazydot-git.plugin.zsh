# Prefer Zsh's full built-in _git completion over Homebrew git's simplified wrapper
# without deleting Homebrew-managed files.
() {
    local builtin_git="${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh/functions/_git"
    if [[ -r "${builtin_git}" ]]; then
        unfunction _git 2>/dev/null
        autoload -Uz "${builtin_git}"
    fi
}
