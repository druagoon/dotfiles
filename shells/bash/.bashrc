# shellcheck shell=bash

# Return early for non-interactive shells
[[ $- != *i* ]] && return

load_bashrc_d() {
    local v file
    for v in "$@"; do
        if [[ -d "$v" ]]; then
            while IFS= read -r -d '' file; do
                # shellcheck source=/dev/null
                . "${file}"
            done < <(find "$v" -type f -name "*.sh" -print0 | sort -z)
        elif [[ -r "$v" ]]; then
            # shellcheck source=/dev/null
            . "$v"
        fi
    done
}

load_bashrc_d ~/.bashrc.d/libs ~/.bashrc.d/plugins ~/.bashrc.d/local
