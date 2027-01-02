# Set locale to US English UTF-8
$env:LANG = "en_US.UTF-8"
$env:LC_ALL = "en_US.UTF-8"
$env:LC_MESSAGES = "en_US.UTF-8"

# Set console and file I/O encoding to UTF-8
if (-not [Console]::IsOutputRedirected) {
    try {
        [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    }
    catch [System.IO.IOException] {
        # Ignore hosts without an attached console handle
    }
}
$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8'
$PSDefaultParameterValues['Set-Content:Encoding'] = 'utf8'
$PSDefaultParameterValues['Add-Content:Encoding'] = 'utf8'

& {
    if (-not (Get-Module -Name PSReadLine)) { return }

    $fzfPath = Get-Command fzf.exe -CommandType Application -ErrorAction Ignore |
        Select-Object -First 1 -ExpandProperty Source
    if (-not $fzfPath) {
        Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
        return
    }

    $complete = {
        $line = $null
        $cursor = 0
        [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
        $result = TabExpansion2 $line $cursor
        $items = $result.CompletionMatches
        if (!$items.Count) { return }

        $index = 0
        if ($items.Count -gt 1) {
            # Keep display text separate from the exact (possibly quoted) insertion.
            $width = [Math]::Min(32, ($items.ListItemText | Measure-Object -Property Length -Maximum).Maximum)
            $rows = for ($i = 0; $i -lt $items.Count; $i++) {
                $item = $items[$i]
                $label = $item.ListItemText -replace '[\r\n\t]+', ' '
                $tip = $item.ToolTip -replace '\s+', ' '
                if ($tip -eq $label -or $tip -eq $item.CompletionText) { $tip = '' }
                "$i`t$($label.PadRight($width))  $tip"
            }

            # Let fzf inherit the terminal's stderr for inline rendering on Windows.
            $start = [Diagnostics.ProcessStartInfo]@{
                FileName = $fzfPath
                Arguments = '--height=~40% --min-height=3 --layout=reverse --info=inline --delimiter=\t --with-nth=2.. --accept-nth=1 --no-multi --no-wrap --bind=tab:down,shift-tab:up --cycle'
                UseShellExecute = $false
                RedirectStandardInput = $true
                RedirectStandardOutput = $true
                StandardInputEncoding = [Text.UTF8Encoding]::new($false)
            }
            $fzf = [Diagnostics.Process]::Start($start)
            try {
                $fzf.StandardInput.WriteLine(($rows -join [Environment]::NewLine))
                $fzf.StandardInput.Close()
                $choice = $fzf.StandardOutput.ReadToEnd()
                $fzf.WaitForExit()
                if ($fzf.ExitCode -in 1, 130) { return }
                if ($fzf.ExitCode -ne 0) { throw "fzf exited with code $($fzf.ExitCode)" }
                $index = [int]::Parse($choice)
            }
            finally {
                $fzf.Dispose()
            }
        }

        [Microsoft.PowerShell.PSConsoleReadLine]::Replace(
            $result.ReplacementIndex, $result.ReplacementLength, $items[$index].CompletionText
        )
    }.GetNewClosure()
    Set-PSReadLineKeyHandler -Key Tab -BriefDescription FuzzyComplete -ScriptBlock $complete
}

function shellproxy {
    param (
        [ValidateSet('show', 'enable', 'disable')]
        [string]$Action
    )

    $isUnix = (Get-Variable -Name IsWindows -ErrorAction SilentlyContinue) -and (-not $IsWindows)

    switch ($Action) {
        'show' {
            "HTTP_PROXY=$env:HTTP_PROXY"
            "HTTPS_PROXY=$env:HTTPS_PROXY"
            "ALL_PROXY=$env:ALL_PROXY"
            "NO_PROXY=$env:NO_PROXY"
            if ($isUnix) {
                "http_proxy=$env:http_proxy"
                "https_proxy=$env:https_proxy"
                "all_proxy=$env:all_proxy"
                "no_proxy=$env:no_proxy"
            }
        }
        'enable' {
            $proxyAddr = if ([string]::IsNullOrEmpty($env:DOT_PROXY_ADDR)) { '127.0.0.1:7890' } else { $env:DOT_PROXY_ADDR }
            if ($proxyAddr -notmatch '^(?:\[([^\[\]/\s]+)\]|([^:\[\]/\s]+)):([1-9][0-9]{0,4})$' -or [int]$Matches[3] -gt 65535) {
                Write-Error "shellproxy: invalid DOT_PROXY_ADDR '$proxyAddr'. Expected host:port or [ipv6]:port."
                return
            }
            $proxyUrl = "http://$proxyAddr"
            $noProxy = if ($env:DOT_NO_PROXY) { $env:DOT_NO_PROXY } else { '127.0.0.1,::1,localhost,.local,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12' }

            $env:HTTP_PROXY = $proxyUrl
            $env:HTTPS_PROXY = $proxyUrl
            $env:NO_PROXY = $noProxy
            if ($isUnix) {
                $env:http_proxy = $proxyUrl
                $env:https_proxy = $proxyUrl
                $env:no_proxy = $noProxy
            }
        }
        'disable' {
            Remove-Item Env:HTTP_PROXY, Env:HTTPS_PROXY, Env:NO_PROXY, Env:ALL_PROXY -ErrorAction SilentlyContinue
            if ($isUnix) {
                Remove-Item Env:http_proxy, Env:https_proxy, Env:no_proxy, Env:all_proxy -ErrorAction SilentlyContinue
            }
        }
        default {
            'Usage: shellproxy [show|enable|disable]'
        }
    }
}

# Auto-enable proxy before loading profile.d scripts when no proxy is configured and the port is reachable
if (-not ($env:HTTP_PROXY -or $env:HTTPS_PROXY -or $env:ALL_PROXY -or $env:http_proxy -or $env:https_proxy -or $env:all_proxy)) {
    $proxyAddr = if (Test-Path Env:DOT_PROXY_ADDR) { $env:DOT_PROXY_ADDR } else { '127.0.0.1:7890' }
    if ($proxyAddr -match '^(?:\[([^\[\]/\s]+)\]|([^:\[\]/\s]+)):([1-9][0-9]{0,4})$' -and [int]$Matches[3] -le 65535) {
        $proxyHost = if ($Matches[1]) { $Matches[1] } else { $Matches[2] }
        $proxyPort = [int]$Matches[3]
        $tcp = [System.Net.Sockets.TcpClient]::new()
        try {
            if ($tcp.ConnectAsync($proxyHost, $proxyPort).Wait(100) -and $tcp.Connected) {
                shellproxy enable
            }
        }
        catch {
            # Proxy port unreachable; leave proxy disabled
        }
        finally {
            $tcp.Dispose()
        }
    }
}

function mklink {
    param (
        [Parameter(Mandatory)]
        [string]$Source,

        [Parameter(Mandatory)]
        [string]$Destination,

        [switch]$Force
    )

    try {
        New-Item -ItemType SymbolicLink -Path $Destination -Target $Source -Force:$Force
    }
    catch {
        Write-Error "Failed to create symbolic link: $($_.Exception.Message)"
    }
}

function clhist {
    # Clear current session history
    Clear-History
    if (Get-Module PSReadLine) {
        [Microsoft.PowerShell.PSConsoleReadLine]::ClearHistory()

        # Clear persisted history file if present
        $historyFile = (Get-PSReadLineOption).HistorySavePath
        if ($historyFile -and (Test-Path -LiteralPath $historyFile)) {
            Clear-Content -LiteralPath $historyFile
        }
    }

    Write-Host "History Cleaned"
}

function Get-CachedInitPath {
    <#
    .SYNOPSIS
        Generates or returns a cached PowerShell init script for an external CLI tool.

    .DESCRIPTION
        Resolves the target executable (including Scoop .shim targets), runs the init
        command when the cache file is missing, metadata has changed, or the cache is
        older than the binary's UTC last-write time, atomically writes the expanded
        script with a metadata header into ~/.cache/pwsh/<Name>.ps1, and returns the
        cache file path for dot-sourcing in the caller's scope.

        Returns $null if the command is not installed on PATH or fails to generate output.

    .PARAMETER Name
        Cache filename stem (without .ps1 extension) under ~/.cache/pwsh.

    .PARAMETER Command
        Executable name to locate on PATH and track for cache invalidation.

    .PARAMETER Arguments
        Arguments passed to the executable to produce the init script on stdout.

    .EXAMPLE
        if ($cacheFile = Get-CachedInitPath -Name 'starship' -Command 'starship' -Arguments @('init', 'powershell', '--print-full-init')) {
            . $cacheFile
        }

    .EXAMPLE
        if ($cacheFile = Get-CachedInitPath -Name 'sfsu' -Command 'sfsu' -Arguments @('hook')) {
            . $cacheFile
        }
    #>
    param (
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [string]$Command,

        [Parameter(Mandatory)]
        [string[]]$Arguments
    )

    $cmd = @(Get-Command $Command -CommandType Application -ErrorAction SilentlyContinue)[0]
    if (-not $cmd) {
        return $null
    }

    # Resolve Scoop .shim target so cache invalidates when the underlying binary updates
    $sourcePath = $cmd.Source
    $shimPath = [System.IO.Path]::ChangeExtension($sourcePath, '.shim')
    if ([System.IO.File]::Exists($shimPath)) {
        foreach ($line in [System.IO.File]::ReadLines($shimPath)) {
            if ($line -match '^\s*path\s*=\s*"?([^"]+)"?\s*$') {
                $target = $Matches[1].Trim()
                if ([System.IO.File]::Exists($target)) {
                    $sourcePath = $target
                }
                break
            }
        }
    }

    $cacheRoot = [System.IO.Path]::Combine($HOME, '.cache', 'pwsh')
    $cacheFile = [System.IO.Path]::Combine($cacheRoot, "$Name.ps1")
    $cmdLine = "$Command $($Arguments -join ' ')"
    $expectedCmdHeader = "# Generated by: $cmdLine"
    $expectedSrcHeader = "# Source: $sourcePath"

    $needsRefresh = -not [System.IO.File]::Exists($cacheFile)
    if (-not $needsRefresh) {
        $needsRefresh = [System.IO.File]::GetLastWriteTimeUtc($sourcePath) -gt [System.IO.File]::GetLastWriteTimeUtc($cacheFile)
    }
    if (-not $needsRefresh) {
        $head = @([System.IO.File]::ReadLines($cacheFile) | Select-Object -First 2)
        if ($head.Count -lt 2 -or $head[0] -ne $expectedCmdHeader -or $head[1] -ne $expectedSrcHeader) {
            $needsRefresh = $true
        }
    }

    if ($needsRefresh) {
        if (-not [System.IO.Directory]::Exists($cacheRoot)) {
            [System.IO.Directory]::CreateDirectory($cacheRoot) | Out-Null
        }

        $body = (& $sourcePath @Arguments) -join "`n"
        if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($body)) {
            return $null
        }

        $header = @(
            $expectedCmdHeader
            $expectedSrcHeader
            "# Generated at: $([DateTime]::UtcNow.ToString('o'))"
            ""
        ) -join "`n"

        $tmpFile = "$cacheFile.$PID.$([Guid]::NewGuid().ToString('N')).tmp"
        try {
            [System.IO.File]::WriteAllText($tmpFile, $header + $body, [System.Text.UTF8Encoding]::new($false))
            Move-Item -LiteralPath $tmpFile -Destination $cacheFile -Force
        }
        finally {
            if ([System.IO.File]::Exists($tmpFile)) {
                [System.IO.File]::Delete($tmpFile)
            }
        }
    }

    return $cacheFile
}

# Load drop-in profile snippets from ~/.config/powershell/profile.d
$profileD = [System.IO.Path]::Combine($HOME, '.config', 'powershell', 'profile.d')
if ([System.IO.Directory]::Exists($profileD)) {
    $scripts = [System.IO.Directory]::GetFiles($profileD, '*.ps1')
    [Array]::Sort($scripts, [System.StringComparer]::OrdinalIgnoreCase)
    foreach ($script in $scripts) {
        . $script
    }
}
