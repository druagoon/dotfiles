# Lazy-load gsudoModule on first gsudo invocation (supports ScriptBlock elevation)
function global:gsudo {
    Remove-Item Function:\gsudo -ErrorAction SilentlyContinue
    if (Import-Module gsudoModule -PassThru -ErrorAction SilentlyContinue) {
        & gsudo @args
    }
    else {
        & (Get-Command gsudo -CommandType Application | Select-Object -First 1) @args
    }
}
