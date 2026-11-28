@echo off
rem Double-click to play the Sith Fireplace full screen on Windows. Add -Mute to silence it.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0play-local.ps1" %*
