
#!/usr/bin/env bash

set -e

echo "Deinstalliere YouTube MPV..."

rm -f "$HOME/.local/bin/youtube2"
rm -f "$HOME/.config/mpv/scripts/cpu.lua"

echo "YouTube MPV wurde entfernt."
echo "mpv, yt-dlp und fzf bleiben installiert."
