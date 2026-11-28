#!/usr/bin/env bash
# Plays the Sith Fireplace loop full screen, forever, on Linux or macOS.
# (Windows: double-click play-local.cmd, or run play-local.ps1.)
# Usage: ./play-local.sh             # play (Esc or q to quit)
#        ./play-local.sh --mute      # no crackle
#        ./play-local.sh --install   # add "Sith Fireplace" to the app launcher / Applications
#        ./play-local.sh --uninstall # remove it again
# Uses mpv, VLC, IINA (macOS) or ffplay, whichever is installed first in that order.
# On macOS with none of them it falls back to QuickTime Player, which is built in.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
VIDEO="$DIR/SithFireplace.mp4"
ICON="$DIR/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"
NAME="Sith Fireplace"
OS="$(uname -s)"
# Apps started from a launcher don't get Homebrew's PATH.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/snap/bin"

if [ "$OS" = Darwin ]; then
  APP="$HOME/Applications/$NAME.app"
  case "${1:-}" in
    --install)
      mkdir -p "$HOME/Applications"
      osacompile -o "$APP" -e "do shell script quoted form of \"$DIR/play-local.sh\" & \" >/dev/null 2>&1 &\""
      echo "Added '$NAME' to $HOME/Applications (find it with Spotlight or Launchpad)."; exit 0 ;;
    --uninstall) rm -rf "$APP"; echo "Removed $APP."; exit 0 ;;
  esac
else
  DESKTOP="$HOME/.local/share/applications/sith-fireplace.desktop"
  case "${1:-}" in
    --install)
      mkdir -p "$(dirname "$DESKTOP")"
      cat > "$DESKTOP" <<EOF
[Desktop Entry]
Type=Application
Name=$NAME
Comment=Full-screen looping Sith fireplace
Exec="$DIR/play-local.sh"
Icon=$( [ -f "$ICON" ] && echo "$ICON" || echo video-x-generic )
Terminal=false
Categories=AudioVideo;Video;
EOF
      chmod +x "$DESKTOP"
      update-desktop-database "$(dirname "$DESKTOP")" 2>/dev/null || true
      echo "Added '$NAME' to your app launcher."; exit 0 ;;
    --uninstall) rm -f "$DESKTOP"; echo "Removed launcher."; exit 0 ;;
  esac
fi

[ -f "$VIDEO" ] || { echo "No $VIDEO yet. Run: NO_APK=1 ./build.sh"; exit 1; }
MUTE=0; [ "${1:-}" = --mute ] && MUTE=1

# Keep the screen awake while the fire is on.
if [ "$OS" = Darwin ]; then
  KEEP="caffeinate -di"
elif command -v systemd-inhibit >/dev/null; then
  KEEP="systemd-inhibit --what=idle:sleep --who=Sith-Fireplace --why=Fireplace-playing"
else
  KEEP=""
fi
# (Word-splitting of $KEEP is intended; no arrays, so this runs on macOS's bash 3.2.)

VLC=""
if command -v vlc >/dev/null; then VLC=vlc
elif [ -x /Applications/VLC.app/Contents/MacOS/VLC ]; then VLC=/Applications/VLC.app/Contents/MacOS/VLC
fi
IINA=""
if command -v iina >/dev/null; then IINA=iina
elif [ -x /Applications/IINA.app/Contents/MacOS/iina-cli ]; then IINA=/Applications/IINA.app/Contents/MacOS/iina-cli
fi

if command -v mpv >/dev/null; then
  # The clip is exactly one picture cycle with a crossfaded soundtrack, so a file loop is seamless.
  M=""; [ $MUTE = 1 ] && M="--mute=yes"
  exec $KEEP mpv --fs --loop-file=inf --no-osc --osd-level=0 --cursor-autohide=always \
       --stop-screensaver=yes --title="$NAME" $M "$VIDEO"
elif [ -n "$VLC" ]; then
  M=""; [ $MUTE = 1 ] && M="--no-audio"
  exec $KEEP "$VLC" --fullscreen --loop --no-video-title-show --qt-minimal-view $M "$VIDEO"
elif [ -n "$IINA" ]; then
  M=""; [ $MUTE = 1 ] && M="--mpv-mute=yes"
  exec $KEEP "$IINA" --keep-running --mpv-fs --mpv-loop-file=inf $M "$VIDEO"
elif command -v ffplay >/dev/null; then
  M=""; [ $MUTE = 1 ] && M="-an"
  exec $KEEP ffplay -fs -loop 0 -loglevel error -window_title "$NAME" $M "$VIDEO"
elif [ "$OS" = Darwin ]; then
  # Built-in fallback: QuickTime Player, looping and full screen ("present").
  # QuickTime keeps the display awake itself while a movie is playing.
  osascript - "$VIDEO" "$MUTE" <<'EOF'
on run argv
  tell application "QuickTime Player"
    activate
    set d to open (POSIX file (item 1 of argv))
    set looping of d to true
    if item 2 of argv is "1" then set muted of d to true
    present d
    play d
  end tell
end run
EOF
else
  echo "Install a player first: sudo apt install mpv   (or VLC)"; exit 1
fi
