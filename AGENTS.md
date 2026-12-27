# Repository Instructions

## Repository Overview

- Modules follow a domain-driven two-level layout (`<category>/<module>`) and are symlinked into target paths by `rotz`.
- Global agent instructions under `ai/agents/` (`AGENTS.md` and `guides/`) are authoritative in English.
  Keep mirrored translations under `ai/agents/i18n/zh-CN/` synchronized whenever editing the English files.

## Formatting & Checks

Use the targets in `Makefile`:

- `make fmt-shell` — format shell scripts with `shfmt`.
- `make fmt-markdown` — lint and format Markdown with `rumdl`.
- `make fmt-toml` — format TOML with `taplo`.
- `make fmt-yaml` — format YAML with `ryl`.
- `make fmt-python` — lint, type-check, and format Python with `ruff`, `ty`, and `isort`.
- `make autocorrect` — fix CJK spacing/spelling in Markdown files.

## Shell Script Conventions

Follow `~/.agents/guides/shell.md` (unbraced `$var` and `$1`–`$9` by default).

Preserve these repository-specific `${...}` exceptions:

- Continuous prompt and color concatenations in `shells/zsh/omz/themes/lazydot.zsh-theme` and `shells/bash/.bashrc.d/plugins/shell.sh` (`host="${user}${at}${hostname}"`).
- URL templates `"http://${host}:${port}"` in `shells/zsh/omz/plugins/lazydot-shellproxy/lazydot-shellproxy.plugin.zsh` and `shells/bash/.bashrc.d/plugins/shellproxy.sh`.

Because `shfmt` and `shellcheck` do not automatically enforce unbraced `$var` style, verify shell script changes with:

```shell
make fmt-shell
bash -n <bash-files>
zsh -n <zsh-files>
shellcheck <bash-files>
rg '\$\{[A-Za-z0-9_]+\}' shells languages dev lint network tools vcs ai .make install.sh
```
