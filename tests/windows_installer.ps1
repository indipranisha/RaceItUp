# Only run inside a disposable GitHub-hosted Windows VM.
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') { throw 'Hosted CI only' }
$folder = Join-Path $env:LOCALAPPDATA 'Programs\RaceItUp'
if (Test-Path $folder) { throw 'Expected a clean user profile' }
$env:RACEITUP_TEST_DATA = Join-Path $folder 'Data'
$exe = Join-Path $folder 'RaceItUp.exe'
$setup = (Resolve-Path 'dist\RaceItUp-Setup.exe').Path
$probe = (Resolve-Path 'tests\install_probe.gd').Path
function Invoke-RaceItUpCheck([string]$Program,[string]$Arguments,[bool]$ExpectFailure=$false) {
    $job = Start-Process -FilePath $Program -ArgumentList $Arguments -PassThru -Wait
    if (($job.ExitCode -ne 0) -ne $ExpectFailure) { throw "$Program returned $($job.ExitCode)" }
}
Invoke-RaceItUpCheck $setup '/S'
Invoke-RaceItUpCheck $exe "--headless --script `"$probe`" -- --first"
$shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'RaceItUp.lnk'
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RaceItUp'
# Make the previous payload distinguishable from a reinstall of the same version.
# Lock the first, middle and last destinations, including after registry writes.
Set-ItemProperty $key DisplayVersion '0.9.3'
Set-ItemProperty $key DisplayName 'Previous installation'
$files = @('RaceItUp.exe','RaceItUp.ico','fmod.dll','fmodstudio.dll',
    'libGodotFmod.windows.template_release.x86_64.dll','Uninstall.exe') | ForEach-Object { Join-Path $folder $_ }
$expected = @{}
foreach ($path in $files) { [IO.File]::AppendAllText($path,'old') }
foreach ($path in ($files + @($shortcut,"$folder\Data\profile.json"))) {
    $expected[$path] = (Get-FileHash -LiteralPath $path).Hash
}
foreach ($locked in @($exe,"$folder\fmodstudio.dll","$folder\Uninstall.exe",$shortcut)) {
    $lock = [IO.File]::Open($locked,'Open','Read','Read')
    try { Invoke-RaceItUpCheck $setup '/S' $true } finally { $lock.Dispose() }
    foreach ($path in $expected.Keys) {
        if ((Get-FileHash -LiteralPath $path).Hash -ne $expected[$path]) { throw "Rollback changed $path after locking $locked" }
    }
    $entry = Get-ItemProperty $key
    if ($entry.DisplayVersion -ne '0.9.3' -or $entry.DisplayName -ne 'Previous installation') { throw 'Registration changed during rollback' }
    if (Get-ChildItem -Directory $folder | Where-Object Name -ne 'Data') { throw 'Leftover installer staging directory' }
}
Invoke-RaceItUpCheck $setup '/S'
Invoke-RaceItUpCheck $exe "--headless --script `"$probe`""
if (!(Test-Path $shortcut)) { throw 'No Start shortcut' }
$icon = Join-Path $folder 'RaceItUp.ico'
if ((Get-FileHash $icon).Hash -ne (Get-FileHash 'branding\icons\RaceItUp.ico').Hash) { throw 'Launcher icon mismatch' }
if ((New-Object -ComObject WScript.Shell).CreateShortcut($shortcut).IconLocation.Split(',')[0] -ne $icon) { throw 'Wrong shortcut icon' }
Invoke-RaceItUpCheck "$folder\Uninstall.exe" "/S _?=$folder"
if ((Test-Path $shortcut) -or (Test-Path $exe) -or !(Test-Path "$folder\Data\profile.json")) { throw 'Uninstall did not preserve only data' }
