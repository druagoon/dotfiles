set_conda_env_path() {
    local conda_envs_dir="${HOME}/.conda/envs"
    local env_dir="${conda_envs_dir}/$1"
    if [[ -d "${env_dir}" ]]; then
        zsh_add_path "${env_dir}/bin"
    fi
}
