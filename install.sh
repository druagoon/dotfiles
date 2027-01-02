#!/usr/bin/env bash

set -Eeuo pipefail

use_color() {
    [[ -z ${NO_COLOR:-} && -t ${1:-1} ]]
}

log_info() {
    if use_color 1; then
        printf '\033[34m==>\033[0m \033[1m%s\033[0m\n' "$*"
    else
        printf '==> %s\n' "$*"
    fi
}

log_status() {
    local name="$1"
    local label="$2"
    local color="$3"
    if use_color 1; then
        printf '%-22s [ %s%s\033[0m ]\n' "$name" "$color" "$label"
    else
        printf '%-22s [ %s ]\n' "$name" "$label"
    fi
}

log_ok() {
    log_status "$1" "OK" $'\033[1;32m'
}

log_skip() {
    log_status "$1" "SKIP" $'\033[1;33m'
}

log_error() {
    if use_color 2; then
        printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2
    else
        printf 'ERROR: %s\n' "$*" >&2
    fi
}

abort() {
    log_error "$*"
    exit 1
}

on_error() {
    local exit_code=$?
    local line="$1"
    trap - ERR
    log_error "Installation failed at line $line (exit code $exit_code)."
    exit "$exit_code"
}

trap 'on_error "$LINENO"' ERR

DEFAULT_DOTFILES_ROOT="$HOME/.dotfiles"
DEFAULT_DOTFILES_GIT_REMOTE="https://github.com/druagoon/dotfiles"
DEFAULT_PROXY_ADDR="127.0.0.1:7890"
DEFAULT_NO_PROXY="127.0.0.1,::1,localhost,.local,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12"

DOTFILES_ROOT="${DOTFILES_ROOT:-$DEFAULT_DOTFILES_ROOT}"
DOTFILES_GIT_REMOTE="${DOTFILES_GIT_REMOTE:-$DEFAULT_DOTFILES_GIT_REMOTE}"

BREW_PREFIX=""
BREW_BIN=""
BREW_EXEC=""

is_macos() {
    [[ "$(uname)" == "Darwin" ]]
}

is_arm64() {
    local arch
    arch="$(uname -m)"
    [[ "$arch" == "arm64" || "$arch" == "aarch64" ]]
}

is_brew_installed() {
    [[ -d "$BREW_PREFIX/opt/${1##*/}" ]]
}

init_env() {
    is_macos || abort "Only supported on macOS."

    if is_arm64; then
        BREW_PREFIX="/opt/homebrew"
    else
        BREW_PREFIX="/usr/local"
    fi
    BREW_BIN="$BREW_PREFIX/bin"
    BREW_EXEC="$BREW_BIN/brew"
}

setup_proxy() {
    if [[ -n ${http_proxy:-} || -n ${https_proxy:-} || -n ${HTTP_PROXY:-} || -n ${HTTPS_PROXY:-} || -n ${all_proxy:-} || -n ${ALL_PROXY:-} ]]; then
        return 0
    fi

    local addr="${PROXY_ADDR-$DEFAULT_PROXY_ADDR}"
    if [[ -z "$addr" ]]; then
        return 0
    fi

    if [[ "$addr" != *:* ]]; then
        abort "Invalid PROXY_ADDR '$addr'. Expected host:port."
    fi

    local host="${addr%:*}"
    local port="${addr##*:}"
    if [[ -z "$host" || -z "$port" ]]; then
        abort "Invalid PROXY_ADDR '$addr'. Expected host:port."
    fi

    if command -v nc >/dev/null 2>&1 && nc -z -w 1 "$host" "$port" >/dev/null 2>&1; then
        local proxy_url="http://$addr"
        local no_proxy_val="${no_proxy:-${NO_PROXY:-$DEFAULT_NO_PROXY}}"
        export http_proxy="$proxy_url"
        export https_proxy="$proxy_url"
        export HTTP_PROXY="$proxy_url"
        export HTTPS_PROXY="$proxy_url"
        export no_proxy="$no_proxy_val"
        export NO_PROXY="$no_proxy_val"
        log_info "Using proxy: $proxy_url"
    fi
}

setup_dirs() {
    local local_bin="$HOME/.local/bin"
    if [[ ! -d "$local_bin" ]]; then
        mkdir -p "$local_bin"
        log_ok local-bin
    else
        log_skip local-bin
    fi
}

setup_ssh() {
    local ssh_dir="$HOME/.ssh"
    local -a dirs=(
        "$ssh_dir"
        "$ssh_dir/config.d"
        "$ssh_dir/config.d/local"
        "$ssh_dir/config.d/private"
        "$ssh_dir/keys"
        "$ssh_dir/sockets"
    )
    local d f

    for d in "${dirs[@]}"; do
        if [[ ! -L "$d" ]]; then
            mkdir -p "$d"
            chmod 700 "$d"
        fi
    done

    for f in "$ssh_dir"/keys/* "$ssh_dir"/id_*; do
        [[ -f "$f" && ! -L "$f" ]] || continue
        if [[ "$f" == *.pub ]]; then
            chmod 644 "$f"
        else
            chmod 600 "$f"
        fi
    done

    for f in \
        "$ssh_dir/config" \
        "$ssh_dir/authorized_keys" \
        "$ssh_dir/known_hosts" \
        "$ssh_dir/known_hosts.old" \
        "$ssh_dir/config.d/local-defaults.conf" \
        "$ssh_dir"/config.d/local/*.conf \
        "$ssh_dir"/config.d/private/*.conf; do
        [[ -f "$f" && ! -L "$f" ]] || continue
        chmod 600 "$f"
    done

    log_ok ssh
}

install_brew() {
    if [[ ! -x "$BREW_EXEC" ]]; then
        bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        log_ok brew
    else
        log_skip brew
    fi
    eval "$("$BREW_EXEC" shellenv)"
}

clone_dotfiles() {
    if [[ ! -d "$DOTFILES_ROOT" ]]; then
        log_info "Cloning dotfiles repository"
        printf '%s ==> %s\n' "$DOTFILES_GIT_REMOTE" "$DOTFILES_ROOT"
        git clone "$DOTFILES_GIT_REMOTE" "$DOTFILES_ROOT"
        log_ok dotfiles
    else
        log_info "Found local dotfiles repository: $DOTFILES_ROOT"
        log_skip dotfiles
    fi
}

install_deps() {
    local -a deps=(
        bash
        gawk
        git
        gnu-sed
        go
        nmap
        starship
        uv
        zsh
        druagoon/brew/icli
        druagoon/brew/rotz
    )
    local -a missing_deps=()
    local pkg

    for pkg in "${deps[@]}"; do
        if is_brew_installed "$pkg"; then
            log_skip "$pkg"
        else
            missing_deps+=("$pkg")
        fi
    done

    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        "$BREW_EXEC" install "${missing_deps[@]}"
        for pkg in "${missing_deps[@]}"; do
            log_ok "$pkg"
        done
    fi
}

setup_zsh() {
    local brew_zsh="$BREW_BIN/zsh"
    local changed=0
    local current_user
    local current_shell

    [[ -x "$brew_zsh" ]] || abort "Homebrew zsh not found at $brew_zsh."

    if ! grep -Fxq "$brew_zsh" /etc/shells; then
        log_info "Adding $brew_zsh to /etc/shells"
        printf '%s\n' "$brew_zsh" | sudo tee -a /etc/shells >/dev/null
        changed=1
    fi

    current_user="$(id -un)"
    current_shell="$(dscl . -read "/Users/$current_user" UserShell | awk '{print $2}')"
    if [[ "$current_shell" != "$brew_zsh" ]]; then
        log_info "Changing login shell to $brew_zsh"
        chsh -s "$brew_zsh"
        changed=1
    fi

    if [[ "$changed" -eq 1 ]]; then
        log_ok zsh-shell
    else
        log_skip zsh-shell
    fi
}

install_omz() {
    local omz_root="$HOME/.oh-my-zsh"
    if [[ ! -d "$omz_root" ]]; then
        RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
            sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
        log_ok oh-my-zsh
    else
        log_skip oh-my-zsh
    fi

    local custom_plugins="$omz_root/custom/plugins"
    local -a third_party_plugins=(
        "https://github.com/zsh-users/zsh-autosuggestions"
        "https://github.com/zsh-users/zsh-syntax-highlighting"
    )
    local url name plugin_dir
    mkdir -p "$custom_plugins"
    for url in "${third_party_plugins[@]}"; do
        name="${url##*/}"
        plugin_dir="$custom_plugins/$name"
        if [[ ! -d "$plugin_dir" ]]; then
            git clone "$url" "$plugin_dir"
            log_ok "$name"
        else
            log_skip "$name"
        fi
    done
}

install_go_tool() {
    local name="$1"
    local repo="$2"
    local cmd_alias="$3"
    local go_bin="${GOBIN:-${GOPATH:-$HOME/.go}/bin}"
    local cmd="$go_bin/$name"

    if [[ ! -x "$cmd" ]]; then
        GOPATH="${GOPATH:-$HOME/.go}" GOBIN="$go_bin" go install "$repo"
        log_ok "$name"
    else
        log_skip "$name"
    fi

    if [[ -n "$cmd_alias" ]]; then
        local target="$go_bin/$cmd_alias"
        if [[ ! -e "$target" && ! -L "$target" ]]; then
            ln -s "./$name" "$target"
        fi
    fi
}

install_go_tools() {
    if ! command -v go >/dev/null 2>&1; then
        log_skip go-tools
        return 0
    fi
    install_go_tool git-checkout-branch github.com/royeo/git-checkout-branch@latest git-cb
    install_go_tool commitizen-go github.com/lintingzhen/commitizen-go@latest git-cz
}

setup_python() {
    if [[ ! -f "$DOTFILES_ROOT/pyproject.toml" ]] || ! command -v uv >/dev/null 2>&1; then
        log_skip dotfiles-venv
        return 0
    fi

    if [[ ! -d "$DOTFILES_ROOT/.venv" ]]; then
        uv python install --directory "$DOTFILES_ROOT"
        uv sync --frozen --project "$DOTFILES_ROOT"
        log_ok dotfiles-venv
    else
        log_skip dotfiles-venv
    fi
}

install_rust() {
    local cargo_root="$HOME/.cargo"
    local cargo_config="$cargo_root/config.toml"
    local rustup_bin="$cargo_root/bin/rustup"
    if [[ ! -x "$rustup_bin" ]]; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
        if [[ -f "$cargo_config" && ! -L "$cargo_config" ]]; then
            mv "$cargo_config" "$cargo_config.bak"
        fi
        log_ok rustup
    else
        log_skip rustup
    fi
}

main() {
    init_env
    setup_proxy

    log_info "Bootstrapping dotfiles environment"
    setup_dirs
    setup_ssh
    install_brew
    clone_dotfiles
    install_deps
    setup_zsh
    install_omz
    install_rust
    install_go_tools
    setup_python

    log_info "Bootstrap complete"
    printf 'Next steps:\n'
    printf '  rotz link\n'
    printf '  brew bundle --file="%s/pkg/brew/Brewfile"  # optional\n' "$DOTFILES_ROOT"
}

main
