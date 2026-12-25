param([ValidateSet('run','test','build','install')][string]$Action = 'install')
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
New-Item -ItemType Directory -Path .tools,dist/windows -Force | Out-Null
Add-Type -AssemblyName System.IO.Compression.FileSystem
function Get-RaceItUpArchive([string] $Suffix) {
    $Name = "Godot_v4.4.1-stable_$Suffix"
    $Archive = Join-Path $PWD ".tools/$Name"
    $Line = Get-Content scripts/SHA512SUMS | Where-Object { $_.EndsWith("  $Name") }
    if (!$Line) { throw "No pinned checksum for $Name" }
    $Expected = ($Line -split '\s+')[0]
    if (!(Test-Path $Archive) -or (Get-FileHash $Archive -Algorithm SHA512).Hash -ne $Expected) {
        Invoke-WebRequest "https://github.com/godotengine/godot-builds/releases/download/4.4.1-stable/$Name" -OutFile $Archive -UseBasicParsing
    }
    if ((Get-FileHash $Archive -Algorithm SHA512).Hash -ne $Expected) { throw "Checksum failed for $Name" }
    return $Archive
}
$Editor = Join-Path $PWD '.tools/Godot_v4.4.1-stable_win64_console.exe'
if (!(Test-Path $Editor)) {
    Expand-Archive (Get-RaceItUpArchive 'win64.exe.zip') .tools -Force
}
& $Editor --headless --path game --import
if ($LASTEXITCODE) { throw 'Import failed' }
if ($Action -eq 'run') { & $Editor --path game; exit $LASTEXITCODE }
if ($Action -eq 'test') { & $Editor --headless --path game --script ../tests/simulation.gd; exit $LASTEXITCODE }
$Template = 'templates/windows_release_x86_64.exe'
$Zip = [IO.Compression.ZipFile]::OpenRead((Get-RaceItUpArchive 'export_templates.tpz'))
try {
    New-Item -ItemType Directory .tools/templates -Force | Out-Null
    [IO.Compression.ZipFileExtensions]::ExtractToFile($Zip.GetEntry($Template), (Join-Path $PWD ".tools/$Template"), $true)
} finally { $Zip.Dispose() }
$Payload = Join-Path $PWD 'dist\windows\RaceItUp.exe'
& $Editor --headless --path game --export-release Windows $Payload
if ($LASTEXITCODE -or !(Test-Path $Payload -PathType Leaf)) { throw 'Windows export failed' }
$Nsis = Get-Command makensis.exe -ErrorAction SilentlyContinue
if ($Nsis) { $Compiler = $Nsis.Source } else { $Compiler = "${env:ProgramFiles(x86)}\NSIS\makensis.exe" }
if (!(Test-Path $Compiler)) { throw 'Install NSIS 3 with the Modern UI and run setup again. The game is already available in dist/windows.' }
Push-Location $PSScriptRoot
try {
    & $Compiler windows.nsi
    if ($LASTEXITCODE -or !(Test-Path '..\dist\RaceItUp-Setup.exe')) { throw 'Installer compilation failed' }
} finally { Pop-Location }
if ($Action -eq 'install') { Start-Process -Wait .\dist\RaceItUp-Setup.exe }
