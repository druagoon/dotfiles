# Shell 指南

适用于 Bash 和 Zsh 脚本、shell 启动/插件配置以及 shell 代码审查。
优先遵循既有仓库惯例；以下默认规则仅在仓库未另行约定时生效，且绝不扩大授权范围。

## 脚本基线与结构

- 独立脚本使用显式 shebang（`#!/usr/bin/env bash` 或 `#!/usr/bin/env zsh`）和 `set -euo pipefail`；绝不在被 source 的 rc、插件或补全文件中设置全局严格选项（`set -e`、`set -u`、`setopt errexit`）。
- 在函数（或 Zsh 匿名函数 `() { ... }`）内用 `local` 限定临时状态，独立脚本用 `trap` 清理临时文件；保持交互式 shell 启动快速，避免阻塞式网络调用。

## 变量展开、引号与可移植性

- 默认优先使用无花括号的 `$var`（及 `$1`–`$9`）；仅在以下场景保留 `${...}`：参数/数组展开（`${var:-default}`、`${var##*/}`、`"${arr[@]}"`、Zsh 展开标志或修饰符）、紧邻标识符字符（`\e[$x;${i}m`）、位置参数 `>= 10`（`${10}`）、紧跟字面 `[` 后缀（`"${var}[1]"`，避免与 Bash 数组下标混淆及触发 Zsh 下标解析）、Zsh 中紧接 `:` 且后随修饰符字母（`"${var}:tag"`，即使在双引号内 `"$var:tag"` 也会展开 `:t`）、URL/`host:port` 模板（`"http://${host}:${port}"`），以及花括号能提升视觉边界的密集多变量拼接。
- 除非明确需要分词或通配展开，否则为变量与命令替换加双引号（`"$var"`、`"$(...)"`、`"${arr[@]}"`）；优先用 `[[ ... ]]` 替代 `[ ... ]`，动态数据输出优先用 `printf` 替代 `echo`，命令参数列表优先用数组而非空格分隔字符串。
- 严格区分 Bash 与 Zsh 语义：不在 Zsh 中使用 Bash 专有特性（`BASH_SOURCE`、`mapfile`），不在 Bash 中使用 Zsh 专有特性（glob 限定符如 `(N)`、`${var:a}`、从 1 开始的数组下标）。

## 验证与工具链

- 使用 `shfmt` 格式化（遵循仓库 `.editorconfig` 或 `Makefile` 目标），用 `bash -n` / `zsh -n` 校验语法，用 `shellcheck` 检查 Bash 脚本（对缺少 shebang 的被 source Bash 文件添加 `# shellcheck shell=bash`，而非大范围关闭规则）。
- 由于 `shfmt` 与 `shellcheck` 均不强制检查无花括号 `$var` 风格，改动 shell 文件后需抽查是否存在非预期的 `${var}` 引用（例如 `rg '\$\{[A-Za-z0-9_]+\}'`）。
