# Lazy-load scoop-completion on first scoop tab completion
Register-ArgumentCompleter -Native -CommandName @('scoop', 'scoop.ps1', 'scoop.cmd') -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorColumn)

    $mod = Import-Module scoop-completion -PassThru -ErrorAction SilentlyContinue
    if (-not $mod) {
        return
    }

    $ownCommandLine = [string]$commandAst
    $relCursor = [Math]::Max(0, $cursorColumn - ($commandAst.Extent.StartColumnNumber - 1))
    $clamped = [Math]::Min($ownCommandLine.Length, $relCursor)
    $prefix = $ownCommandLine.Substring(0, $clamped)
    $argList = (($prefix -replace '^\S+\s*') + ' ' * ($relCursor - $clamped)).TrimStart()

    & $mod { param($a) ScoopTabExpansion $a } $argList
}
