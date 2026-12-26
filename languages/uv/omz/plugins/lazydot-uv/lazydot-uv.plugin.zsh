# Remove superseded patch versions of uv-managed Python, keeping the latest per minor
uv_prune_python() {
    uv python list --managed-python --only-installed --output-format json \
        | jq -r 'unique_by(.key) | group_by([.implementation, .version_parts.major, .version_parts.minor])[] | sort_by(.version_parts.patch) | .[:-1][].key' \
        | while IFS= read -r key; do
            uv python uninstall "$key"
        done
}
