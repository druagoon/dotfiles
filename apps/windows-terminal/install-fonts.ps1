$ErrorActionPreference = 'Stop'

$source = 'https://raw.githubusercontent.com/romkatv/powerlevel10k-media/master'
$styles = 'Regular', 'Bold', 'Italic', 'Bold Italic'

$directory = Join-Path $env:LOCALAPPDATA 'Microsoft/Windows/Fonts'
$key = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
New-Item -ItemType Directory -Path $directory -Force | Out-Null
if (-not (Test-Path $key)) {
    New-Item -Path $key | Out-Null
}

foreach ($style in $styles) {
    $name = "MesloLGS NF $style"
    $file = Join-Path $directory "$name.ttf"
    $value = "$name (TrueType)"
    $registered = (Get-Item $key).GetValue($value)
    if ($registered -and $registered -ne $file) {
        throw "$name is already registered at $registered"
    }

    if (-not (Test-Path -LiteralPath $file)) {
        $temp = New-TemporaryFile
        try {
            Invoke-WebRequest -Uri "$source/$name.ttf" -OutFile $temp.FullName
            Copy-Item -LiteralPath $temp.FullName -Destination $file
        } finally {
            Remove-Item -LiteralPath $temp.FullName
        }
    }

    if (-not $registered) {
        New-ItemProperty -Path $key -Name $value -PropertyType String -Value $file | Out-Null
    }
}
