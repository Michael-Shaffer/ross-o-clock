# install.ps1 - Copies ross-o-clock.ps1 to %LOCALAPPDATA%\RossOClock and
# registers a daily scheduled task for the current user.
#
# Usage (Windows PowerShell 5.1, no admin needed):
#   powershell -ExecutionPolicy Bypass -File install.ps1 [-At '9:25 PM']
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall
#
#   -At         When the warning window opens (default 9:25 PM). Apps close
#               when its countdown ends, 5 minutes later (9:30 PM).
#   -Uninstall  Remove the scheduled task and the installed copy.
#
# Run it again after editing ross-o-clock.ps1 to install the new version.
#
# Run it from a normal terminal (Windows Terminal, or WSL in it), not from
# inside a packaged app such as Claude desktop: Windows redirects that app's
# AppData writes into its own sandbox, so the task cannot find the script.

param(
    [string]$At = '9:25 PM',
    [switch]$Uninstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$TaskName   = "Ross o'clock"
$InstallDir = Join-Path $env:LOCALAPPDATA 'RossOClock'
$Script     = Join-Path $InstallDir 'ross-o-clock.ps1'

if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Remove-Item $InstallDir -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Removed scheduled task and $InstallDir"
    exit 0
}

# Copy out of the repo so the task does not depend on WSL being up.
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'ross-o-clock.ps1') $Script -Force

$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}"' -f $Script)
$trigger = New-ScheduledTaskTrigger -Daily -At $At
# Only when you are logged in (it needs your desktop), and never catch up on a
# missed run: a PC woken at 1 AM should not start closing things.
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Hours 1) -MultipleInstances IgnoreNew

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger `
    -Principal $principal -Settings $settings -Force | Out-Null

Write-Host "Installed. Warning window opens daily at $At; apps close 5 minutes later."
Write-Host "Test now:  powershell -ExecutionPolicy Bypass -File `"$Script`" -WarnSeconds 15 -DryRun"
