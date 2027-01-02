<!-- markdownlint-disable MD033 MD036 -->

<h1>dotfiles</h1>

My dotfiles for configuring the development environment, managed by [rotz](https://github.com/volllly/rotz).

**Table of Contents**

- [Prerequisites](#prerequisites)
	- [Enpass (Optional)](#enpass-optional)
	- [Clash Verge Rev](#clash-verge-rev)
	- [iTerm2 (Optional)](#iterm2-optional)
- [Directory Structure](#directory-structure)
- [Installation](#installation)
	- [macOS](#macos)
	- [Windows](#windows)
	- [Environment Variables](#environment-variables)
- [Initialization](#initialization)

## Prerequisites

### [Enpass](https://www.enpass.io/) (Optional)

> Password and credentials manager

### [Clash Verge Rev](https://github.com/clash-verge-rev/clash-verge-rev)

> Rule-based custom proxy GUI powered by Mihomo (Clash Meta)

### [iTerm2](https://iterm2.com/) (Optional)

> Terminal emulator as alternative to Apple's Terminal app

## Directory Structure

All modules follow a domain-driven two-level layout (`<category>/<module>`), using lowercase kebab-case names:

- `ai/`: AI coding agents and local LLM tools (`agents`, `codex`, `kasetto`, `ollama`)
- `apps/`: Desktop GUI applications and window/input utilities
- `dev/`: General development tools, containers, databases, and editors (`docker`, `mysql`, `stow`, `vim`, `xcode`)
- `languages/`: Programming languages, runtimes, and toolchains (`go`, `node`, `python`, `rust`)
- `lint/`: Linters, formatters, spell-checkers, and editor conventions (`autocorrect`, `cspell`, `editorconfig`, `mbake`, `rumdl`, `ryl`, `taplo`, `yamlfmt`)
- `network/`: SSH, file transfer, proxies, and network diagnostics (`aria2`, `curl`, `nali`, `nmap`, `ssh`, `tssh`, `wget`)
- `pkg/`: Package managers, registries, and related utilities (`brew`, `cargo-binstall`, `conda`, `mas`, `pip`, `pypi`, `scoop`, `sfsu`, `uv`, `winget`)
- `shells/`: Shell configs, environment management, prompts, and Oh My Zsh customizations (`bash`, `direnv`, `pwsh`, `starship`, `zsh`)
- `tools/`: Media utilities and local scripts (`ffmpeg`, `gsudo`, `os`, `yt-dlp`)
- `vcs/`: Version control systems and repository helpers (`git`, `gitnr`, `github-cli`, `posh-git`)

Within each module, common integration and configuration files follow these conventions:

- `config/`: Application configuration targeting `~/.config/` (or platform equivalents) without a redundant `<app>` directory; filename exceptions that would duplicate `config` (for example `network/nali/config.yaml`) and direct `$HOME` dotfiles remain at the module root.
- `omz/`: Oh My Zsh plugins, themes, and completions targeting `~/.oh-my-zsh/custom/`.
- `pwsh/`: PowerShell `profile.d` scripts targeting `~/.config/powershell/profile.d/`.

## Installation

### macOS

Run the bootstrap script on macOS to install Homebrew, clone this repository, install core dependencies (including `rotz`), configure Homebrew Zsh, Oh My Zsh, and Rust via `rustup`:

```shell
curl -fsSL https://raw.githubusercontent.com/druagoon/dotfiles/main/install.sh | bash
```

When running over a pipe, pass environment variables to `bash`:

```shell
curl -fsSL https://raw.githubusercontent.com/druagoon/dotfiles/main/install.sh | PROXY_ADDR=127.0.0.1:7897 bash
```

### Windows

Run the bootstrap script from a normal (non-elevated) PowerShell terminal to create `~/.ssh` (tightening NTFS ACLs on existing private keys), install core `winget` packages (`Git.Git`, `Microsoft.PowerShell`, `gerardog.gsudo`), install Scoop with the `extras` and `volllly` buckets, clone this repository, install core Scoop packages (`aria2`, `rotz`, `scoop-completion`, `sfsu`, `starship`, `posh-git`, `uv`), and sync `.venv`:

```powershell
irm https://raw.githubusercontent.com/druagoon/dotfiles/main/install.ps1 | iex
```

To pass environment variables when running over a pipe, set them before invoking the script:

```powershell
$env:PROXY_ADDR = '127.0.0.1:7890'; irm https://raw.githubusercontent.com/druagoon/dotfiles/main/install.ps1 | iex
```

### Environment Variables

| Variable              | Default                                | Description                                                                                         |
| --------------------- | -------------------------------------- | --------------------------------------------------------------------------------------------------- |
| `DOTFILES_ROOT`       | `~/.dotfiles`                          | Local path where the repository is cloned.                                                          |
| `DOTFILES_GIT_REMOTE` | `https://github.com/druagoon/dotfiles` | Git remote URL used when cloning the repository.                                                    |
| `PROXY_ADDR`          | `127.0.0.1:7890`                       | `host:port` auto-probed when no standard proxy env var is set; set to `""` to disable auto-probing. |

## Initialization

Link the configurations to their respective locations using `rotz`:

```shell
rotz link
```

Use `rotz install` with module paths to install selected tools and their dependencies:

```shell
rotz install /pkg/uv /lint/cspell /vcs/gitnr
```

On Windows, install PowerShell 7 before running `rotz install` because the repository uses `pwsh` to execute commands.

For the stable Microsoft Store version of Windows Terminal, back up any existing `LocalState/settings.json` outside the link target before linking.

```powershell
rotz install /apps/windows-terminal
rotz link /apps/windows-terminal
```

The installer registers [MesloLGS NF](https://github.com/romkatv/powerlevel10k-media) for the current user.
After a fresh font installation, sign out and back in to load the fonts.
If Windows denies symbolic link creation and both paths are on the same volume, use `rotz link --link-type hard /apps/windows-terminal`.
Recreate a hard link if Git or Windows Terminal replaces either file instead of editing it in place.
On macOS, sign in to the Mac App Store before installing Enpass.
