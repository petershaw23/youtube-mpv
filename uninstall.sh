#!/usr/bin/env bash

set -euo pipefail

DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/youtube-mpv"
OLD_LUA="${XDG_CONFIG_HOME:-$HOME/.config}/mpv/scripts/cpu.lua"

echo "Deinstalliere YouTube MPV..."

# Nur Dateien löschen, die erkennbar aus diesem Projekt stammen
# (youtube2 war der frühere Name)
for f in "$HOME/.local/bin/youtube" "$HOME/.local/bin/youtube2"; do
    if [[ -f $f ]] && grep -q 'ytsearch' "$f"; then
        rm -f "$f"
    fi
done

rm -f "$DATA_DIR/cpu.lua"
rmdir "$DATA_DIR" 2>/dev/null || true

if [[ -f $OLD_LUA ]] && grep -qF 'CPU: %d%%  |  FPS' "$OLD_LUA"; then
    rm -f "$OLD_LUA"
fi

echo "YouTube MPV wurde entfernt."
echo "mpv, yt-dlp und fzf bleiben installiert."
