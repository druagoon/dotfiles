# Kasetto

[Kasetto](https://github.com/pivoshenko/kasetto) syncs skills, commands, subagents, MCP servers, instructions, and plugins from declared sources into supported AI agents.
It records resolved sources and installed assets in a scope-specific `kasetto.lock`, which it uses to update or remove assets it manages.

The global configuration declares `find-skills` from `vercel-labs/skills` and `git-commit` from `github/awesome-copilot` for the agents listed in `kasetto.yaml`.
The [agents module](../agents/README.md) also links local skills under those names to the Claude Code and shared agent skill directories.
Choose one manager for those paths before applying a global sync.
Kasetto can replace the existing symlinks with copies of the upstream skills.

## Setup

With Homebrew on macOS or Scoop on Windows, run the following from this repository.

```shell
rotz install ai/kasetto
rotz link ai/kasetto
```

`rotz link` deploys the configuration to `~/.config/kasetto/kasetto.yaml`.
If you use a custom `XDG_CONFIG_HOME`, pass the repository's `config/kasetto.yaml` path with `--config`.

The `_kasetto` completion for Oh My Zsh on macOS and the PowerShell 7 `profile.d` script load completions for `kst` and `kasetto` on the first Tab press.

## Sync

Edit [config/kasetto.yaml](config/kasetto.yaml) using the [configuration reference](https://kasetto.dev/docs/configuration).
Preview the global changes from any directory by passing the deployed configuration explicitly.

```shell
kst sync --config ~/.config/kasetto/kasetto.yaml --dry-run
```

Review any removals before dropping `--dry-run`.
Global sync reconciles the assets tracked by the existing global lock, including assets removed from the configuration.
