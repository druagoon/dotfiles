if (-not $env:TAPLO_CONFIG) {
    $taploConfig = [System.IO.Path]::Combine($HOME, '.config', 'taplo', 'taplo.toml')
    if ([System.IO.File]::Exists($taploConfig)) {
        $env:TAPLO_CONFIG = $taploConfig
    }
}
