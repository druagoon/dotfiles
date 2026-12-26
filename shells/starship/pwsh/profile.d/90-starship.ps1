# Skip prompt initialization in dumb or non-interactive redirected shells
if ($env:TERM -ne 'dumb' -and -not [Console]::IsOutputRedirected) {
    if ($cacheFile = Get-CachedInitPath -Name 'starship' -Command 'starship' -Arguments @('init', 'powershell', '--print-full-init')) {
        . $cacheFile
    }
}
