
#!/usr/bin/env bash

set -e

INSTALL_DIR="$HOME/.local/bin"
MPV_SCRIPT_DIR="$HOME/.config/mpv/scripts"

echo "================================"
echo "       YouTube MPV Installer"
echo "================================"

# Abhängigkeiten prüfen
MISSING=()

for cmd in mpv yt-dlp fzf; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        MISSING+=("$cmd")
    fi
done

if (( ${#MISSING[@]} > 0 )); then
    echo
    echo "Fehlende Abhängigkeiten:"
    printf ' - %s\n' "${MISSING[@]}"
    echo
    echo "Bitte zuerst installieren."
    exit 1
fi

# Verzeichnisse erstellen
mkdir -p "$INSTALL_DIR"
mkdir -p "$MPV_SCRIPT_DIR"

# Dateien installieren
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

install -m 755 "$SCRIPT_DIR/youtube2.sh" \
    "$INSTALL_DIR/youtube2"

install -m 644 "$SCRIPT_DIR/cpu.lua" \
    "$MPV_SCRIPT_DIR/cpu.lua"

echo
echo "Installation erfolgreich!"
echo
echo "YouTube-Player: $INSTALL_DIR/youtube2"
echo "mpv Lua:        $MPV_SCRIPT_DIR/cpu.lua"
echo
echo "Aufruf:"
echo "youtube2"
echo
echo "Falls ~/.local/bin nicht im PATH liegt:"
echo 'export PATH="$HOME/.local/bin:$PATH"'
