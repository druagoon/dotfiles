set_conda_env_path() {
    if [[ -z "${1:-}" ]]; then
        print -u2 "Usage: set_conda_env_path <env_name>"
        return 1
    fi

    local conda_envs_dir="${HOME}/.conda/envs"
    local env_dir="${conda_envs_dir}/$1"
    if [[ -d "${env_dir}/bin" ]]; then
        zsh_add_path -m "${env_dir}/bin"
    else
        print -u2 "set_conda_env_path: environment '$1' not found under ${conda_envs_dir}"
        return 1
    fi
}
