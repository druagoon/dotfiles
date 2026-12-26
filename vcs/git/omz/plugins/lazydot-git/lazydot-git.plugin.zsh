() {
    {
        # $1 -> cmd name
        # $2 -> cmd repository
        # $3 -> cmd alias
        _lazydot_git_install_go_repo() {
            local go_bin="${GOBIN}"
            if [[ -z "${go_bin}" ]]; then
                local go_path="$(go env GOPATH)"
                if [[ -z "${go_path}" ]]; then
                    return
                fi
                go_bin="${go_path}/bin"
            fi

            local name="$1"
            local repo="$2"
            local cmd_alias="$3"
            local cmd="$go_bin/${name}"
            if [[ ! -f "${cmd}" ]]; then
                echo "go install \"${repo}\""
                go install "${repo}"
            fi
            if [[ ! -x "${cmd}" ]]; then
                chmod +x "${cmd}"
            fi

            if [[ -n "${cmd_alias}" ]]; then
                local target="${go_bin}/${cmd_alias}"
                if [[ ! -f "${target}" ]]; then
                    (cd "${go_bin}" && ln -sv "./${name}" "${cmd_alias}")
                fi
            fi
        }

        _lazydot_git_install_git_cb() {
            local args=(
                git-checkout-branch
                github.com/royeo/git-checkout-branch@latest
                git-cb
            )
            _lazydot_git_install_go_repo "${args[@]}"
        }

        _lazydot_git_install_git_cz() {
            local args=(
                commitizen-go
                github.com/lintingzhen/commitizen-go@latest
                git-cz
            )
            _lazydot_git_install_go_repo "${args[@]}"
        }

        _lazydot_git_delete_brew_completions() {
            local brew_prefix="$(brew --prefix)"
            local completions_dir="${brew_prefix}/share/zsh/site-functions"
            # Automatically clean up the truncated git completions brought by brew
            [[ -e "${completions_dir}/_git" ]] && rm "${completions_dir}/_git" "${completions_dir}/git-completion.bash" 2>/dev/null
        }

        _lazydot_git_install_git_cb
        _lazydot_git_install_git_cz
        _lazydot_git_delete_brew_completions
    } always {
        unfunction \
            _lazydot_git_install_go_repo \
            _lazydot_git_install_git_cb \
            _lazydot_git_install_git_cz \
            _lazydot_git_delete_brew_completions 2>/dev/null
    }
}
