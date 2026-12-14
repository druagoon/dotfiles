CONDA_ENVS_DIR="${HOME}/.conda/envs"

set_conda_env_path() {
    local env_dir="$CONDA_ENVS_DIR/$1"
    if [[ -d "${env_dir}" ]]; then
        zsh_add_path "${env_dir}/bin"
    fi
}
