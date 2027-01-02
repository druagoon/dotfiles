Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Ensure TLS 1.2 for HTTPS downloads in Windows PowerShell 5.1
try {
    [System.Net.ServicePointManager]::SecurityProtocol = (
        [System.Net.ServicePointManager]::SecurityProtocol -bor
        [System.Net.SecurityProtocolType]::Tls12
    )
}
catch {
    # Ignore on runtimes where ServicePointManager is restricted
}

$script:Esc = [char]27
$script:DefaultDotfilesRoot = [System.IO.Path]::Combine($HOME, '.dotfiles')
$script:DefaultDotfilesGitRemote = 'https://github.com/druagoon/dotfiles'
$script:DefaultProxyAddr = '127.0.0.1:7890'
$script:DefaultNoProxy = '127.0.0.1,::1,localhost,.local,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12'

$script:DotfilesRoot = if (-not [string]::IsNullOrEmpty($env:DOTFILES_ROOT)) {
    $env:DOTFILES_ROOT
}
else {
    $script:DefaultDotfilesRoot
}

$script:DotfilesGitRemote = if (-not [string]::IsNullOrEmpty($env:DOTFILES_GIT_REMOTE)) {
    $env:DOTFILES_GIT_REMOTE
}
else {
    $script:DefaultDotfilesGitRemote
}

$script:DetectedProxyAddr = $null
$script:DetectedProxyUrl = $null

function Test-UseColor {
    return ([string]::IsNullOrEmpty($env:NO_COLOR) -and -not [Console]::IsOutputRedirected)
}

function Write-LogInfo {
    param (
        [Parameter(Mandatory)]
        [string]$Message
    )

    if (Test-UseColor) {
        Write-Host "$($script:Esc)[34m==>$($script:Esc)[0m $($script:Esc)[1m$Message$($script:Esc)[0m"
    }
    else {
        Write-Host "==> $Message"
    }
}

function Write-LogStatus {
    param (
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [string]$Label,

        [Parameter(Mandatory)]
        [string]$ColorCode
    )

    if (Test-UseColor) {
        $text = '{0,-24} [ {1}{2}{3}[0m ]' -f $Name, $ColorCode, $Label, $script:Esc
    }
    else {
        $text = '{0,-24} [ {1} ]' -f $Name, $Label
    }
    Write-Host $text
}

function Write-LogOk {
    param (
        [Parameter(Mandatory)]
        [string]$Name
    )

    Write-LogStatus -Name $Name -Label 'OK' -ColorCode "$($script:Esc)[1;32m"
}

function Write-LogSkip {
    param (
        [Parameter(Mandatory)]
        [string]$Name
    )

    Write-LogStatus -Name $Name -Label 'SKIP' -ColorCode "$($script:Esc)[1;33m"
}

function Write-LogError {
    param (
        [Parameter(Mandatory)]
        [string]$Message
    )

    if ([string]::IsNullOrEmpty($env:NO_COLOR) -and -not [Console]::IsErrorRedirected) {
        [Console]::Error.WriteLine("$($script:Esc)[1;31mERROR:$($script:Esc)[0m $Message")
    }
    else {
        [Console]::Error.WriteLine("ERROR: $Message")
    }
}

function Stop-Install {
    param (
        [Parameter(Mandatory)]
        [string]$Message
    )

    throw [System.InvalidOperationException]::new($Message)
}

function Test-IsAdmin {
    $identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [System.Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-ScoopRoot {
    if (-not [string]::IsNullOrEmpty($env:SCOOP)) {
        return $env:SCOOP
    }
    return [System.IO.Path]::Combine($HOME, 'scoop')
}

function Test-ScoopPresent {
    if (Get-Command scoop -ErrorAction SilentlyContinue) {
        return $true
    }
    $shim = [System.IO.Path]::Combine((Get-ScoopRoot), 'shims', 'scoop.ps1')
    return (Test-Path -LiteralPath $shim)
}

function Update-SessionPath {
    $candidates = New-Object 'System.Collections.Generic.List[string]'
    foreach ($scope in @('Machine', 'User')) {
        $raw = [Environment]::GetEnvironmentVariable('Path', $scope)
        if (-not [string]::IsNullOrEmpty($raw)) {
            $candidates.Add($raw)
        }
    }
    if (-not [string]::IsNullOrEmpty($env:Path)) {
        $candidates.Add($env:Path)
    }

    $scoopShims = [System.IO.Path]::Combine((Get-ScoopRoot), 'shims')
    if (Test-Path -LiteralPath $scoopShims) {
        $candidates.Add($scoopShims)
    }

    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $entries = New-Object 'System.Collections.Generic.List[string]'

    foreach ($chunk in $candidates) {
        foreach ($part in ($chunk -split ';')) {
            $trimmed = $part.Trim()
            if ([string]::IsNullOrEmpty($trimmed)) {
                continue
            }
            if ($seen.Add($trimmed)) {
                $entries.Add($trimmed)
            }
        }
    }

    $env:Path = ($entries -join ';')
}

function Invoke-Native {
    param (
        [Parameter(Mandatory)]
        [string]$Command,

        [Parameter()]
        [string[]]$Arguments = @()
    )

    $global:LASTEXITCODE = 0
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) {
        Stop-Install "Command '$Command $($Arguments -join ' ')' failed with exit code $LASTEXITCODE."
    }
}

function Invoke-Scoop {
    param (
        [Parameter(Mandatory)]
        [string[]]$Arguments
    )

    $global:LASTEXITCODE = 0
    & scoop @Arguments
    if ($LASTEXITCODE -ne 0) {
        Stop-Install "Command 'scoop $($Arguments -join ' ')' failed with exit code $LASTEXITCODE."
    }
}

function Test-WingetInstalled {
    param (
        [Parameter(Mandatory)]
        [string]$Id
    )

    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $global:LASTEXITCODE = 0
        & winget list --exact --id $Id --accept-source-agreements *> $null
        return ($LASTEXITCODE -eq 0)
    }
    finally {
        $ErrorActionPreference = $prevEap
    }
}

function Test-ScoopAppInstalled {
    param (
        [Parameter(Mandatory)]
        [string]$Package
    )

    $parts = $Package.Split('/')
    $appName = $parts[$parts.Length - 1]
    $currentDir = [System.IO.Path]::Combine((Get-ScoopRoot), 'apps', $appName, 'current')
    return [System.IO.Directory]::Exists($currentDir)
}

function Test-ScoopBucketInstalled {
    param (
        [Parameter(Mandatory)]
        [string]$Bucket
    )

    $bucketDir = [System.IO.Path]::Combine((Get-ScoopRoot), 'buckets', $Bucket)
    return [System.IO.Directory]::Exists($bucketDir)
}

function Initialize-Env {
    if ($env:OS -ne 'Windows_NT') {
        Stop-Install 'Only supported on Windows.'
    }

    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Stop-Install 'winget is required. Install or update App Installer from Microsoft Store.'
    }

    if (-not (Test-ScoopPresent) -and (Test-IsAdmin)) {
        Stop-Install 'Scoop cannot be installed from an elevated (Administrator) prompt. Re-run in a normal PowerShell window.'
    }
}

function Set-Proxy {
    if ($env:HTTP_PROXY -or $env:HTTPS_PROXY -or $env:ALL_PROXY) {
        if (-not [string]::IsNullOrEmpty($env:HTTPS_PROXY)) {
            $script:DetectedProxyUrl = $env:HTTPS_PROXY
        }
        elseif (-not [string]::IsNullOrEmpty($env:HTTP_PROXY)) {
            $script:DetectedProxyUrl = $env:HTTP_PROXY
        }
        return
    }

    $addr = if (Test-Path Env:PROXY_ADDR) { $env:PROXY_ADDR } else { $script:DefaultProxyAddr }
    if ([string]::IsNullOrEmpty($addr)) {
        return
    }

    if ($addr -notmatch '^(?:\[([^\[\]/\s]+)\]|([^:\[\]/\s]+)):([1-9][0-9]{0,4})$' -or [int]$Matches[3] -gt 65535) {
        Stop-Install "Invalid PROXY_ADDR '$addr'. Expected host:port or [ipv6]:port."
    }

    $proxyHost = if ($Matches[1]) { $Matches[1] } else { $Matches[2] }
    $proxyPort = [int]$Matches[3]

    $tcp = [System.Net.Sockets.TcpClient]::new()
    try {
        if ($tcp.ConnectAsync($proxyHost, $proxyPort).Wait(1000) -and $tcp.Connected) {
            $proxyUrl = "http://$addr"
            $noProxyVal = if (-not [string]::IsNullOrEmpty($env:NO_PROXY)) { $env:NO_PROXY } else { $script:DefaultNoProxy }
            $env:HTTP_PROXY = $proxyUrl
            $env:HTTPS_PROXY = $proxyUrl
            $env:NO_PROXY = $noProxyVal
            $script:DetectedProxyAddr = $addr
            $script:DetectedProxyUrl = $proxyUrl
            Write-LogInfo "Using proxy: $proxyUrl"
        }
    }
    catch {
        # Proxy port unreachable; leave proxy disabled
    }
    finally {
        $tcp.Dispose()
    }
}

function Initialize-Dirs {
    $localBin = [System.IO.Path]::Combine([System.IO.Path]::Combine($HOME, '.local'), 'bin')
    if (-not (Test-Path -LiteralPath $localBin)) {
        New-Item -ItemType Directory -Path $localBin -Force | Out-Null
        Write-LogOk 'local-bin'
    }
    else {
        Write-LogSkip 'local-bin'
    }
}

function Initialize-Ssh {
    $sshDir = [System.IO.Path]::Combine($HOME, '.ssh')
    $configD = [System.IO.Path]::Combine($sshDir, 'config.d')
    $dirs = @(
        $sshDir
        $configD
        [System.IO.Path]::Combine($configD, 'local')
        [System.IO.Path]::Combine($configD, 'private')
        [System.IO.Path]::Combine($sshDir, 'keys')
    )

    foreach ($d in $dirs) {
        if (-not (Test-Path -LiteralPath $d)) {
            New-Item -ItemType Directory -Path $d -Force | Out-Null
        }
    }

    $currentSid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $keyCandidates = New-Object 'System.Collections.Generic.List[System.IO.FileInfo]'

    $keysDir = [System.IO.Path]::Combine($sshDir, 'keys')
    if (Test-Path -LiteralPath $keysDir) {
        foreach ($item in @(Get-ChildItem -LiteralPath $keysDir -File -Force)) {
            $keyCandidates.Add($item)
        }
    }

    if (Test-Path -LiteralPath $sshDir) {
        foreach ($item in @(Get-ChildItem -LiteralPath $sshDir -Filter 'id_*' -File -Force)) {
            $keyCandidates.Add($item)
        }
    }

    foreach ($file in $keyCandidates) {
        if (($file.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
            continue
        }
        if ($file.Extension -eq '.pub') {
            continue
        }

        $prevEap = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            $global:LASTEXITCODE = 0
            & icacls.exe $file.FullName /inheritance:r /grant:r "*${currentSid}:(F)" > $null
            if ($LASTEXITCODE -ne 0) {
                Stop-Install "Failed to tighten ACL on '$($file.FullName)' (icacls exit code $LASTEXITCODE)."
            }
        }
        finally {
            $ErrorActionPreference = $prevEap
        }
    }

    Write-LogOk 'ssh'
}

function Install-WingetDeps {
    $deps = @(
        'Git.Git'
        'Microsoft.PowerShell'
        'gerardog.gsudo'
    )

    $installedAny = $false
    foreach ($id in $deps) {
        if (Test-WingetInstalled -Id $id) {
            Write-LogSkip $id
        }
        else {
            Invoke-Native -Command 'winget' -Arguments @(
                'install'
                '--exact'
                '--id'
                $id
                '--accept-package-agreements'
                '--accept-source-agreements'
            )
            Write-LogOk $id
            $installedAny = $true
        }
    }

    if ($installedAny) {
        Update-SessionPath
    }
}

function Install-Scoop {
    Update-SessionPath

    if (-not (Test-ScoopPresent)) {
        $policy = Get-ExecutionPolicy -Scope CurrentUser
        if ($policy -notin @('RemoteSigned', 'Unrestricted', 'Bypass')) {
            Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
        }

        $irmParams = @{
            Uri = 'https://get.scoop.sh'
        }
        if (-not [string]::IsNullOrEmpty($script:DetectedProxyUrl)) {
            $irmParams['Proxy'] = $script:DetectedProxyUrl
        }
        $installerScript = Invoke-RestMethod @irmParams
        Invoke-Expression $installerScript

        Update-SessionPath
        Write-LogOk 'scoop'
    }
    else {
        Write-LogSkip 'scoop'
    }

    if (-not [string]::IsNullOrEmpty($script:DetectedProxyAddr)) {
        $scoopConfigPath = [System.IO.Path]::Combine(
            [System.IO.Path]::Combine($HOME, '.config'),
            'scoop',
            'config.json'
        )
        $hasProxy = $false
        if (Test-Path -LiteralPath $scoopConfigPath) {
            try {
                $scoopConfig = Get-Content -LiteralPath $scoopConfigPath -Raw | ConvertFrom-Json
                if (
                    $scoopConfig -and
                    $scoopConfig.PSObject.Properties['proxy'] -and
                    -not [string]::IsNullOrWhiteSpace([string]$scoopConfig.proxy)
                ) {
                    $hasProxy = $true
                }
            }
            catch {
                $hasProxy = $false
            }
        }
        if (-not $hasProxy) {
            Invoke-Scoop -Arguments @('config', 'proxy', $script:DetectedProxyAddr)
        }
    }

    if (-not (Test-ScoopBucketInstalled -Bucket 'extras')) {
        Invoke-Scoop -Arguments @('bucket', 'add', 'extras')
        Write-LogOk 'scoop-bucket:extras'
    }
    else {
        Write-LogSkip 'scoop-bucket:extras'
    }

    if (-not (Test-ScoopBucketInstalled -Bucket 'volllly')) {
        Invoke-Scoop -Arguments @('bucket', 'add', 'volllly', 'https://github.com/volllly/scoop-bucket')
        Write-LogOk 'scoop-bucket:volllly'
    }
    else {
        Write-LogSkip 'scoop-bucket:volllly'
    }
}

function Initialize-Dotfiles {
    if (-not (Test-Path -LiteralPath $script:DotfilesRoot)) {
        Write-LogInfo 'Cloning dotfiles repository'
        Write-Host "$($script:DotfilesGitRemote) ==> $($script:DotfilesRoot)"
        Invoke-Native -Command 'git' -Arguments @('clone', $script:DotfilesGitRemote, $script:DotfilesRoot)
        Write-LogOk 'dotfiles'
    }
    else {
        Write-LogInfo "Found local dotfiles repository: $($script:DotfilesRoot)"
        Write-LogSkip 'dotfiles'
    }
}

function Install-ScoopDeps {
    $deps = @(
        'aria2'
        'volllly/rotz'
        'extras/scoop-completion'
        'extras/sfsu'
        'starship'
        'extras/posh-git'
        'uv'
    )

    $missing = New-Object 'System.Collections.Generic.List[string]'
    foreach ($pkg in $deps) {
        if (Test-ScoopAppInstalled -Package $pkg) {
            Write-LogSkip $pkg
        }
        else {
            $missing.Add($pkg)
        }
    }

    if ($missing.Count -gt 0) {
        $remaining = New-Object 'System.Collections.Generic.List[string]'
        if ($missing.Contains('aria2')) {
            Invoke-Scoop -Arguments @('install', 'aria2')
            Write-LogOk 'aria2'
            foreach ($pkg in $missing) {
                if ($pkg -ne 'aria2') {
                    $remaining.Add($pkg)
                }
            }
        }
        else {
            foreach ($pkg in $missing) {
                $remaining.Add($pkg)
            }
        }

        if ($remaining.Count -gt 0) {
            $installArgs = @('install') + @($remaining)
            Invoke-Scoop -Arguments $installArgs
            foreach ($pkg in $remaining) {
                Write-LogOk $pkg
            }
        }

        Update-SessionPath
    }
}

function Initialize-Python {
    $pyproject = [System.IO.Path]::Combine($script:DotfilesRoot, 'pyproject.toml')
    if (-not (Test-Path -LiteralPath $pyproject) -or -not (Get-Command uv -ErrorAction SilentlyContinue)) {
        Write-LogSkip 'dotfiles-venv'
        return
    }

    $venvDir = [System.IO.Path]::Combine($script:DotfilesRoot, '.venv')
    if (-not (Test-Path -LiteralPath $venvDir)) {
        Invoke-Native -Command 'uv' -Arguments @('python', 'install', '--directory', $script:DotfilesRoot)
        Invoke-Native -Command 'uv' -Arguments @('sync', '--frozen', '--project', $script:DotfilesRoot)
        Write-LogOk 'dotfiles-venv'
    }
    else {
        Write-LogSkip 'dotfiles-venv'
    }
}

function Invoke-Bootstrap {
    Initialize-Env
    Set-Proxy

    Write-LogInfo 'Bootstrapping dotfiles environment'
    Initialize-Dirs
    Initialize-Ssh
    Install-WingetDeps
    Install-Scoop
    Initialize-Dotfiles
    Install-ScoopDeps
    Initialize-Python

    Write-LogInfo 'Bootstrap complete'
    Write-Host 'Next steps:'
    Write-Host '  Open a new PowerShell 7 (pwsh) window, then run:'
    Write-Host '  rotz link'
    Write-Host '  rotz install /apps/windows-terminal  # optional'
    Write-Host '  rotz link /apps/windows-terminal     # optional'
    Write-Host '  gsudo rotz install /pkg/winget       # optional (requires elevation)'
}

try {
    Invoke-Bootstrap
}
catch {
    Write-LogError $_.Exception.Message
    if ($PSCommandPath) {
        exit 1
    }
    $global:LASTEXITCODE = 1
    return
}
