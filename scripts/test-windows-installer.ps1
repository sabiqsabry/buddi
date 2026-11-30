# Installs, starts and removes the release installer, checking each step. It changes the
# current user's installed programs, so it is meant for a build machine.
param([Parameter(Mandatory)] [string] $Setup)
$ErrorActionPreference = "Stop"

$folder = Join-Path $env:LOCALAPPDATA "Programs\buddi"
$program = Join-Path $folder "buddi.exe"
$uninstall = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\buddi"
$shortcut = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\buddi.lnk"
$data = Join-Path $env:APPDATA "buddi"
if (Test-Path $folder) { throw "buddi is already installed here; not touching it." }

$failures = [System.Collections.Generic.List[string]]::new()
function Check($condition, [string] $what) {
    if ($condition) { Write-Host "  ok    $what" } else { Write-Host "  FAIL  $what"; $failures.Add($what) }
}

function Install {
    # Not -Wait: that also waits for the copy of buddi the installer leaves running.
    $process = Start-Process (Resolve-Path $Setup) -ArgumentList "/S" -PassThru
    $null = $process.Handle   # So that ExitCode is available afterwards.
    $done = $process.WaitForExit(120000)
    Check ($done -and $process.ExitCode -eq 0) "the installer succeeds"
}

function Running { @(Get-Process buddi -ErrorAction SilentlyContinue) }

function Wait-For([scriptblock] $condition, [int] $seconds = 15) {
    $end = (Get-Date).AddSeconds($seconds)
    while (-not (& $condition)) {
        if ((Get-Date) -gt $end) { return $false }
        Start-Sleep -Milliseconds 500
    }
    $true
}

Install
foreach ($file in "buddi.exe", "Uninstall.exe", "THIRD_PARTY_NOTICES.md") {
    Check (Test-Path (Join-Path $folder $file)) "$file is installed"
}
Check (Test-Path $shortcut) "the Start menu has buddi"
Check ((Get-ItemProperty $uninstall -ErrorAction SilentlyContinue).DisplayName -ceq "buddi") `
    "it is listed under installed apps as buddi"
$version = (Get-Item $program).VersionInfo
Check ($version.ProductName -ceq "buddi" -and $version.FileDescription -ceq "buddi") "the program carries its name"

# Something of the user's, which removing the program must leave.
New-Item -ItemType Directory -Force $data | Out-Null
$keepsake = Join-Path $data "installer-test.txt"
Set-Content $keepsake "kept"

Check (Wait-For { (Running).Count -eq 1 }) "installing starts it in the tray"
$first = (Running)[0].Id
# A second launch hands over to the first.
Start-Process $program -ArgumentList "--show", "notes"
Start-Sleep -Seconds 3
Check ((Running).Count -eq 1) "only one copy runs"
Install   # Over a running copy, as an update does.
Check (Wait-For { -not (Get-Process -Id $first -ErrorAction SilentlyContinue) }) "updating closes the running copy first"

# The command the installer uses returns only once buddi has gone, so that its file can
# be replaced or removed.
Check (Wait-For { (Running).Count -eq 1 }) "the updated copy starts"
Start-Sleep -Seconds 3
$running = (Running)[0]
$null = $running.Handle
$quit = Start-Process $program -ArgumentList "--quit" -PassThru
$null = $quit.Handle
Check ($quit.WaitForExit(90000)) "--quit finishes"
Check ($running.HasExited) "and returns only once buddi has closed"
Start-Process $program -ArgumentList "--login"
Check (Wait-For { (Running).Count -eq 1 }) "it starts again"
Start-Sleep -Seconds 3   # Removed while it runs.

Start-Process (Join-Path $folder "Uninstall.exe") -ArgumentList "/S" -Wait
# The uninstaller continues from a temporary copy of itself.
Wait-For { -not (Test-Path $folder) -and -not (Test-Path $uninstall) } 30 | Out-Null
Start-Sleep -Seconds 2
Check (-not (Test-Path $folder)) "uninstalling removes the program"
Check (-not (Test-Path $uninstall)) "and its entry"
Check (-not (Test-Path $shortcut)) "and its shortcut"
Check ((Running).Count -eq 0) "and nothing keeps running"
Check (Test-Path $keepsake) "your notes, history and settings are kept"
Remove-Item $keepsake

if ($failures.Count) { throw "$($failures.Count) check(s) failed." }
Write-Host "The installer works."
