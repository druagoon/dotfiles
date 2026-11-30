# Lazy-load scoop-completion on first scoop tab completion
Register-ArgumentCompleter -Native -CommandName @('scoop', 'scoop.ps1', 'scoop.cmd') -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorColumn)

    $mod = Import-Module scoop-completion -PassThru -ErrorAction SilentlyContinue
    if (-not $mod) {
        return
    }

    $ownCommandLine = [string]$commandAst
    $ownCommandLine = $ownCommandLine.Substring(0, [Math]::Min($ownCommandLine.Length, $cursorColumn))
    $argList = (($ownCommandLine -replace '^\S+\s*') + ' ' * ($cursorColumn - $ownCommandLine.Length)).TrimStart()

    & $mod { param($a) ScoopTabExpansion $a } $argList
}
