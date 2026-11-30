# Load cached sfsu hook (accelerates scoop subcommands)
if ($cacheFile = Get-CachedInitPath -Name 'sfsu' -Command 'sfsu' -Arguments @('hook')) {
    . $cacheFile
}
