# ross-o-clock.ps1 - Shows a warning window, then closes Steam games and
# Discord and starts Bob Ross.
#
# Usage (Windows PowerShell 5.1):
#   powershell -ExecutionPolicy Bypass -File ross-o-clock.ps1 [-WarnSeconds N] [-DryRun]
#
#   -WarnSeconds  Length of the countdown before closing apps (default 300 = 5 min).
#   -DryRun       Show the window, list what would be closed and open Bob Ross,
#                 but close nothing.
#
# Normally started by the "Ross o'clock" scheduled task (see install.ps1) at
# 9:25 PM, so the apps close at 9:30 PM.
#
# Window buttons:
#   Ross now      - skip the rest of the countdown.
#   Snooze 10 min - hide the window and restart the countdown in 10 minutes
#                   (one snooze per night).
#   Skip tonight  - do nothing tonight.

param(
    [int]$WarnSeconds = 300,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --- Settings -----------------------------------------------------------------

# Official Bob Ross channel playlist: "The Joy of Painting (Full Episodes)".
$BobRossUrl = 'https://www.youtube.com/playlist?list=PLAEQD0ULngi67rwmhrkNjMZKvyCReqDV4'

$DiscordNames  = @('Discord', 'DiscordPTB', 'DiscordCanary')
$SnoozeMinutes = 10
$MaxSnoozes    = 1
# Seconds a game gets to close its own window before it is force-stopped.
$GracefulSeconds = 10

# --- Helpers --------------------------------------------------------------------

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# Every running process that is a Steam game (lives under any Steam library's
# steamapps\common folder) or Discord. The Steam client itself is left alone.
function Get-Targets {
    $procs = Get-CimInstance Win32_Process -Property ProcessId, Name, ExecutablePath
    $procs | Where-Object {
        ($_.ExecutablePath -and $_.ExecutablePath -like '*\steamapps\common\*') -or
        ($DiscordNames -contains [IO.Path]::GetFileNameWithoutExtension($_.Name))
    }
}

function Stop-Targets {
    $targets = @(Get-Targets)
    if ($targets.Count -eq 0) { return @() }

    # Ask nicely first: close the main window, like clicking X.
    foreach ($t in $targets) {
        $p = Get-Process -Id $t.ProcessId -ErrorAction SilentlyContinue
        if ($p -and $p.MainWindowHandle -ne 0) { [void]$p.CloseMainWindow() }
    }

    $deadline = (Get-Date).AddSeconds($GracefulSeconds)
    while ((Get-Date) -lt $deadline) {
        $alive = @($targets | Where-Object { Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue })
        if ($alive.Count -eq 0) { break }
        Start-Sleep -Milliseconds 500
    }

    # Then force whatever is left (Discord hides to the tray instead of exiting).
    foreach ($t in $targets) {
        Stop-Process -Id $t.ProcessId -Force -ErrorAction SilentlyContinue
    }
    return $targets
}

# Shows the countdown window. Returns 'go', 'snooze' or 'skip'.
function Show-Warning([int]$seconds, [bool]$canSnooze) {
    $script:choice    = 'go'
    $script:remaining = $seconds

    $form = New-Object System.Windows.Forms.Form
    $form.Text            = "Ross o'clock"
    $form.Size            = New-Object System.Drawing.Size(420, 200)
    $form.StartPosition   = 'CenterScreen'
    $form.FormBorderStyle = 'FixedDialog'
    $form.MaximizeBox     = $false
    $form.MinimizeBox     = $false
    $form.TopMost         = $true

    $label = New-Object System.Windows.Forms.Label
    $label.Location  = New-Object System.Drawing.Point(20, 20)
    $label.Size      = New-Object System.Drawing.Size(370, 70)
    $label.Font      = New-Object System.Drawing.Font('Segoe UI', 12)
    $label.TextAlign = 'MiddleCenter'
    $form.Controls.Add($label)

    $updateLabel = {
        $m = [math]::Floor($script:remaining / 60)
        $s = $script:remaining % 60
        $label.Text = ("Ross o'clock in {0}:{1:00}`nSave your game. Steam games and Discord will close." -f $m, $s)
    }
    & $updateLabel

    $makeButton = {
        param($text, $x, $result)
        $b = New-Object System.Windows.Forms.Button
        $b.Text     = $text
        $b.Location = New-Object System.Drawing.Point($x, 110)
        $b.Size     = New-Object System.Drawing.Size(115, 32)
        $b.Tag      = $result
        $b.Add_Click({ $script:choice = $this.Tag; $this.FindForm().Close() })
        $form.Controls.Add($b)
        $b
    }
    $now    = & $makeButton 'Ross now' 20 'go'
    $snooze = & $makeButton ("Snooze {0} min" -f $SnoozeMinutes) 145 'snooze'
    $skip   = & $makeButton 'Skip tonight' 270 'skip'
    $snooze.Enabled = $canSnooze
    $form.AcceptButton = $now

    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 1000
    $timer.Add_Tick({
        $script:remaining--
        if ($script:remaining -le 0) {
            $timer.Stop()
            $script:choice = 'go'
            $form.Close()
        } else {
            & $updateLabel
        }
    })
    $form.Add_Shown({ $form.Activate(); $timer.Start() })
    # Closing the window with X counts as "go": the countdown is the default.
    [void]$form.ShowDialog()
    $timer.Dispose()
    $form.Dispose()
    return $script:choice
}

# --- Main -----------------------------------------------------------------------

$snoozesUsed = 0
while ($true) {
    $choice = Show-Warning $WarnSeconds ($snoozesUsed -lt $MaxSnoozes)
    if ($choice -eq 'skip') { exit 0 }
    if ($choice -eq 'snooze') {
        $snoozesUsed++
        Start-Sleep -Seconds ($SnoozeMinutes * 60)
        continue
    }
    break
}

if ($DryRun) {
    $names = @(Get-Targets | ForEach-Object { '{0} (pid {1})' -f $_.Name, $_.ProcessId })
    if ($names.Count -eq 0) { $names = @('(nothing running)') }
    [void][System.Windows.Forms.MessageBox]::Show(
        "Dry run. Would close:`n`n" + ($names -join "`n") + "`n`nOpening Bob Ross now.",
        "Ross o'clock")
    Start-Process $BobRossUrl
    exit 0
}

[void](Stop-Targets)
Start-Process $BobRossUrl
