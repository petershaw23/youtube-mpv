#!/usr/bin/env bash

set -euo pipefail

BIN_DIR="$HOME/.local/bin"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/youtube-mpv"
OLD_LUA="${XDG_CONFIG_HOME:-$HOME/.config}/mpv/scripts/cpu.lua"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "================================"
echo "       YouTube MPV Installer"
echo "================================"

# Abhängigkeiten prüfen
MISSING=()

for cmd in mpv yt-dlp fzf; do
    command -v "$cmd" >/dev/null 2>&1 || MISSING+=("$cmd")
done

if (( ${#MISSING[@]} > 0 )); then
    echo
    echo "Fehlende Abhängigkeiten:"
    printf ' - %s\n' "${MISSING[@]}"
    echo
    echo "Bitte zuerst installieren."
    exit 1
fi

install -Dm 755 "$SCRIPT_DIR/youtube.sh" "$BIN_DIR/youtube"
install -Dm 644 "$SCRIPT_DIR/cpu.lua" "$DATA_DIR/cpu.lua"

# Frühere Versionen haben cpu.lua global installiert (lief in jedem mpv)
if [[ -f $OLD_LUA ]] && grep -qF 'CPU: %d%%  |  FPS' "$OLD_LUA"; then
    rm -f "$OLD_LUA"
    echo
    echo "Alte globale cpu.lua entfernt: $OLD_LUA"
fi

echo
echo "Installation erfolgreich!"
echo
echo "YouTube-Player: $BIN_DIR/youtube"
echo "mpv Lua:        $DATA_DIR/cpu.lua"
echo
echo "Aufruf: youtube [Suchbegriff]"

if ! command -v deno >/dev/null 2>&1; then
    echo
    echo "Hinweis: Deno nicht gefunden. yt-dlp braucht für YouTube eine"
    echo "JavaScript-Runtime, sonst fehlen Formate oder es kommt zu Fehlern."
    echo "Siehe https://github.com/yt-dlp/yt-dlp/issues/15012"
fi

if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo
    echo "$BIN_DIR liegt nicht im PATH:"
    echo 'export PATH="$HOME/.local/bin:$PATH"'
fi
