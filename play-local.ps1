# Plays the Sith Fireplace loop full screen, forever, on Windows.
# Easiest: double-click play-local.cmd. From PowerShell:
#   .\play-local.ps1              # play (Esc or q to quit)
#   .\play-local.ps1 -Mute        # no crackle
#   .\play-local.ps1 -Install     # add "Sith Fireplace" to the Start menu
#   .\play-local.ps1 -Uninstall   # remove it again
# Uses mpv, VLC or ffplay, whichever is installed first in that order
# (winget install VideoLAN.VLC  or  winget install mpv). With none of them it opens
# the video in your default player, which won't loop or go full screen by itself.
param([switch]$Mute, [switch]$Install, [switch]$Uninstall)
$ErrorActionPreference = 'Stop'
$Dir   = $PSScriptRoot
$Video = Join-Path $Dir 'SithFireplace.mp4'
$Name  = 'Sith Fireplace'

if ($Install -or $Uninstall) { $Lnk = Join-Path ([Environment]::GetFolderPath('Programs')) "$Name.lnk" }
if ($Install) {
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($Lnk)
    $s.TargetPath = Join-Path $Dir 'play-local.cmd'
    $s.WorkingDirectory = $Dir
    $s.WindowStyle = 7   # start minimised, so no console window flashes up
    $s.Description = 'Full-screen looping Sith fireplace'
    $s.Save()
    Write-Host "Added '$Name' to the Start menu."; exit 0
}
if ($Uninstall) { Remove-Item -ErrorAction SilentlyContinue $Lnk; Write-Host 'Removed it from the Start menu.'; exit 0 }

if (-not (Test-Path $Video)) {
    Write-Host "No $Video yet. Build it first: NO_APK=1 ./build.sh (in Git Bash or WSL)"; exit 1
}

function Find-Player($cmd, $paths) {
    $c = Get-Command $cmd -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in $paths) { if ($p -and (Test-Path $p)) { return $p } }
    return $null
}
$mpv = Find-Player 'mpv' @("$env:ProgramFiles\mpv\mpv.exe", "$env:LOCALAPPDATA\Programs\mpv\mpv.exe")
$vlc = Find-Player 'vlc' @("$env:ProgramFiles\VideoLAN\VLC\vlc.exe", "${env:ProgramFiles(x86)}\VideoLAN\VLC\vlc.exe")
$ffplay = Find-Player 'ffplay' @()

# Keep the display awake while the fire is on (mpv and VLC also do this themselves).
Add-Type -Namespace Win32 -Name Power -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint esFlags);
'@
[void][Win32.Power]::SetThreadExecutionState(0x80000003)  # CONTINUOUS | SYSTEM | DISPLAY

try {
    if ($mpv) {
        # The clip is exactly one picture cycle with a crossfaded soundtrack, so a file loop is seamless.
        $a = @('--fs', '--loop-file=inf', '--no-osc', '--osd-level=0', '--cursor-autohide=always',
               '--stop-screensaver=yes', "--title=$Name")
        if ($Mute) { $a += '--mute=yes' }
        & $mpv @a $Video
    } elseif ($vlc) {
        $a = @('--fullscreen', '--loop', '--no-video-title-show', '--qt-minimal-view')
        if ($Mute) { $a += '--no-audio' }
        Start-Process -Wait $vlc -ArgumentList ($a + "`"$Video`"")
    } elseif ($ffplay) {
        $a = @('-fs', '-loop', '0', '-loglevel', 'error', '-window_title', $Name)
        if ($Mute) { $a += '-an' }
        & $ffplay @a $Video
    } else {
        Write-Host 'No mpv, VLC or ffplay found, so opening it in your default player.'
        Write-Host 'For a seamless full-screen loop: winget install VideoLAN.VLC'
        Start-Process $Video
    }
} finally {
    [void][Win32.Power]::SetThreadExecutionState(0x80000000)  # back to normal
}
