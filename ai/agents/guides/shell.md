# Shell Guide

Apply to Bash and Zsh scripts, shell startup/plugin configs, and shell code review.
Follow existing repository conventions first; these defaults apply when the repo does not specify otherwise and never expand authorization.

## Script Baseline & Structure

- Use explicit shebangs (`#!/usr/bin/env bash` or `#!/usr/bin/env zsh`) and `set -euo pipefail` for standalone scripts; never set shell-global strict options (`set -e`, `set -u`, `setopt errexit`) inside sourced rc, plugin, or completion files.
- Scope temporary state with `local` in functions (or Zsh anonymous functions `() { ... }`), clean up temp files with `trap` in standalone scripts, and keep interactive shell startup files fast and free of blocking network calls.

## Variable Expansion, Quoting & Portability

- Prefer unbraced `$var` (and `$1`–`$9`) by default; reserve `${...}` for parameter/array expansions (`${var:-default}`, `${var##*/}`, `"${arr[@]}"`, Zsh expansion flags or modifiers), adjacent identifier characters (`\e[$x;${i}m`), positional parameters `>= 10` (`${10}`), literal `[` suffixes (`"${var}[1]"`, avoiding Bash array-subscript ambiguity and Zsh subscripting), Zsh `:` followed by modifier letters (`"${var}:tag"`, where even double-quoted `"$var:tag"` expands `:t`), URL/`host:port` templates (`"http://${host}:${port}"`), and dense multi-variable concatenations where braces improve visual boundaries.
- Quote variable and command expansions (`"$var"`, `"$(...)"`, `"${arr[@]}"`) unless word splitting or globbing is explicitly intended; prefer `[[ ... ]]` over `[ ... ]`, `printf` over `echo` for dynamic data, and arrays over whitespace-delimited strings for command arguments.
- Keep Bash and Zsh semantics distinct: avoid Bash-only features (`BASH_SOURCE`, `mapfile`) in Zsh and Zsh-only features (glob qualifiers like `(N)`, `${var:a}`, 1-based array indexing) in Bash.

## Verification & Tooling

- Format with `shfmt` (respecting repo `.editorconfig` or `Makefile` targets), validate syntax with `bash -n` / `zsh -n`, and lint Bash scripts with `shellcheck` (adding `# shellcheck shell=bash` to sourced Bash files without shebangs rather than broadly disabling rules).
- Because neither `shfmt` nor `shellcheck` enforces unbraced `$var` style, spot-check modified shell files for unintended `${var}` references (for example `rg '\$\{[A-Za-z0-9_]+\}'`).
