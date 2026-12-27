function Get-ProxifierRules {
    param (
        [string]$Path = "."
    )

    $files = fd `
        --type f `
        -e exe `
        -e com `
        -e bat `
        -e cmd `
        . $Path

    # Extract filenames, deduplicate, and sort
    $names = $files |
    ForEach-Object {
        [System.IO.Path]::GetFileName($_)
    } |
    Sort-Object -Unique

    # 1. Raw paths (display only)
    Write-Host "Files:"
    $files | ForEach-Object {
        Write-Host $_
    }

    # 2. Sorted filenames (display only)
    Write-Host "`nSorted Result:"
    $names | ForEach-Object {
        Write-Host $_
    }

    # 3. Semicolon + newline joined result (pipeline output)
    Write-Host "`nJoined Result:"
    $names |
    ForEach-Object {
        if ($_ -match '[\s;"$&|<>*?()]') {
            '"' + $_.Replace('"', '\"') + '"'
        }
        else {
            $_
        }
    } |
    Join-String -Separator ";`n"
}
