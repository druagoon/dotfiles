if ($PSVersionTable.PSVersion.Major -lt 7) { return }

& {
    foreach ($name in 'uv', 'uvx') {
        $generator = if ($name -eq 'uv') { 'generate-shell-completion' } else { '--generate-shell-completion' }
        $loader = {
            param($wordToComplete, $commandAst, $cursorPosition)

            $app = Get-Command $name -CommandType Application -ErrorAction Ignore |
                Select-Object -First 1
            if (-not $app) { return }

            $source = & $app.Source $generator powershell | Out-String
            if ($LASTEXITCODE -ne 0 -or -not $source.Trim()) { return }

            # Capture the generated completer so it can handle the current Tab press.
            function Register-ArgumentCompleter {
                param([switch]$Native, [string[]]$CommandName, [scriptblock]$ScriptBlock)
                $ScriptBlock
            }

            $completer = & ([scriptblock]::Create($source))
            if ($completer -isnot [scriptblock]) { return }

            Microsoft.PowerShell.Core\Register-ArgumentCompleter -Native -CommandName $name -ScriptBlock $completer
            & $completer $wordToComplete $commandAst $cursorPosition
        }.GetNewClosure()

        Register-ArgumentCompleter -Native -CommandName $name -ScriptBlock $loader
    }
}
