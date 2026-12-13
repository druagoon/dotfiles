# Lazy-load posh-git on first git tab completion.
# git-aliases auto-loads silently from PSModulePath on first command invocation.
Register-ArgumentCompleter -Native -CommandName @('git', 'tgit', 'gitk') -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    Import-Module posh-git -ErrorAction SilentlyContinue
    if ($global:GitPromptSettings) {
        $global:GitPromptSettings.EnablePromptStatus = $false
        $global:GitPromptSettings.EnableFileStatus = $false
    }

    if (Get-Command Expand-GitCommand -ErrorAction SilentlyContinue) {
        $padLength = $cursorPosition - $commandAst.Extent.StartOffset
        $textToComplete = $commandAst.ToString().PadRight($padLength, ' ').Substring(0, $padLength)
        Expand-GitCommand $textToComplete
    }
}
