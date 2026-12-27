<!-- markdownlint-disable MD033 MD036 -->
<h1>dotfiles</h1>

My dotfiles for configuring the development environment, managed by [rotz](https://github.com/volllly/rotz).

**Table of Contents**

- [Prerequisites](#prerequisites)
  - [Enpass (Optional)](#enpass-optional)
  - [Clash](#clash)
  - [iTerm2 (Optional)](#iterm2-optional)
- [Directory Structure](#directory-structure)
- [Installation](#installation)
- [Initialization](#initialization)

## Prerequisites

### [Enpass](https://www.enpass.io/) (Optional)

> Password and credentials mananger

### [Clash](https://github.com/Dreamacro/clash)

> Rule-based custom proxy with GUI based on clash

- [Clash Verge](https://github.com/clash-verge-rev/clash-verge-rev)
- [ClashX Pro](https://install.appcenter.ms/users/clashx/apps/clashx-pro/distribution_groups/public)
- [ClashX](https://github.com/yichengchen/clashX)

### [iTerm2](https://iterm2.com/) (Optional)

> Terminal emulator as alternative to Apple's Terminal app

## Directory Structure

All modules follow a domain-driven two-level layout (`<category>/<module>`), using lowercase kebab-case names:

- `ai/`: AI coding agents and local LLM tools (`agents`, `claude`, `codex`, `gemini`, `kasetto`, `ollama`)
- `apps/`: Desktop GUI applications and window/input utilities
- `dev/`: General development tools, containers, databases, build helpers, and editors (`cobra`, `docker`, `makefiles`, `mysql`, `stow`, `vim`, `xcode`)
- `languages/`: Programming languages, version managers, and language package tools (`go`, `java`, `python`, `rust`, `conda`, `nvm`, `pip`, `pyenv`, `pypi`, `uv`)
- `lint/`: Linters, formatters, spell-checkers, and editor conventions (`autocorrect`, `cspell`, `editorconfig`, `mbake`, `rumdl`, `ryl`, `taplo`, `yamlfmt`)
- `network/`: SSH, file transfer, proxies, and network diagnostics (`aria2`, `curl`, `nali`, `nmap`, `ssh`, `tssh`, `wget`)
- `pkg/`: System-level package managers (`brew`, `scoop`, `sfsu`, `winget`)
- `shells/`: Shell configs, prompts, and Oh My Zsh customizations (`bash`, `pwsh`, `starship`, `zsh`)
- `tools/`: Media utilities and local scripts (`ffmpeg`, `gsudo`, `os`, `yt-dlp`)
- `vcs/`: Version control systems and repository helpers (`git`, `gitnr`, `github-cli`, `posh-git`, `svn`)

Within each module, common integration and configuration files follow these conventions:

- `config/`: Application configuration targeting `~/.config/` (or platform equivalents) without a redundant `<app>` directory; filename exceptions that would duplicate `config` (for example `apps/ghostty/config`, `network/nali/config.yaml`) and direct `$HOME` dotfiles remain at the module root.
- `omz/`: Oh My Zsh plugins, themes, and completions targeting `~/.oh-my-zsh/custom/`.
- `pwsh/`: PowerShell `profile.d` scripts targeting `~/.config/powershell/profile.d/`.

## Installation

Run the bootstrap script on macOS to install Homebrew, clone this repository, install core dependencies (including `rotz`), configure Homebrew Zsh, Oh My Zsh, and Rust via `rustup`:

```shell
curl -fsSL https://raw.githubusercontent.com/druagoon/dotfiles/main/install.sh | bash
```

Supported environment variables:

| Variable              | Default                                | Description                                                                                         |
| --------------------- | -------------------------------------- | --------------------------------------------------------------------------------------------------- |
| `DOTFILES_ROOT`       | `~/.dotfiles`                          | Local path where the repository is cloned.                                                          |
| `DOTFILES_GIT_REMOTE` | `https://github.com/druagoon/dotfiles` | Git remote URL used when cloning the repository.                                                    |
| `PROXY_ADDR`          | `127.0.0.1:7890`                       | `host:port` auto-probed when no standard proxy env var is set; set to `""` to disable auto-probing. |

When running over a pipe, pass environment variables to `bash`:

```shell
curl -fsSL https://raw.githubusercontent.com/druagoon/dotfiles/main/install.sh | PROXY_ADDR=127.0.0.1:7897 bash
```

## Initialization

Link the configurations to their respective locations using `rotz`:

```shell
rotz link
```

This setup ensures that your development environment is consistent and easily reproducible across different machines.
