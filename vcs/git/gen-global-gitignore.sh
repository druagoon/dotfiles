#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
VCS_DIR="${PROJECT_ROOT}/vcs"
GLOBAL_GITIGNORE="${VCS_DIR}/git/.gitignore_global"
GITNR_ARGS=(
    ghg:Windows
    ghg:macOS
    ghg:VisualStudioCode
    "file:${HOME}/.config/gitnr/templates/User.gitignore"
)
HOME_PATTERN="$(printf '%s\n' "$HOME" | sed 's/[][\\.^$*|]/\\&/g')"
TMP_FILE="$(mktemp "${GLOBAL_GITIGNORE}.XXXXXX")"
trap 'rm -f "$TMP_FILE"' EXIT

gitnr create "${GITNR_ARGS[@]}" \
    | sed "s|${HOME_PATTERN}|~|g" \
    | awk '
        # Keep two pending lines so the whole frame can be aligned together.
        NR > 2 {
            if (middle ~ /^###  File: ~\/.+  ###$/ && top ~ /^###-+###$/ && $0 == top) {
                border = sprintf("%*s", length(middle) - 6, "")
                gsub(/ /, "-", border)
                border = "###" border "###"
                print border
                $0 = border
            } else {
                print top
            }
        }
        { top = middle; middle = $0 }
        END {
            if (NR > 1) print top
            if (NR > 0) print middle
        }
    ' >"$TMP_FILE"

mv "$TMP_FILE" "$GLOBAL_GITIGNORE"
