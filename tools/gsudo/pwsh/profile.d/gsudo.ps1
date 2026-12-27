# Lazy-load gsudoModule on first gsudo invocation (supports ScriptBlock elevation)
function global:gsudo {
    $mod = Import-Module gsudoModule -PassThru -ErrorAction SilentlyContinue
    $exe = $null
    if (-not $mod) {
        $exe = Get-Command gsudo -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $exe) {
            Write-Error "gsudo is not installed or not found on PATH."
            return
        }
    }

    Remove-Item Function:\gsudo -ErrorAction SilentlyContinue
    if ($mod) {
        if ($MyInvocation.ExpectingInput) {
            $input | & gsudo @args
        }
        else {
            & gsudo @args
        }
    }
    else {
        if ($MyInvocation.ExpectingInput) {
            $input | & $exe @args
        }
        else {
            & $exe @args
        }
    }
}
