#!/usr/bin/env bash

set -uo pipefail

SEARCH_RESULTS=20
# AV1 wird ausgeschlossen (auf älterer Hardware oft nicht flüssig)
NO_AV1='[vcodec!^=av01][vcodec!^=av1]'
AUTO="Automatisch (beste Qualität)"

die() {
    echo "Fehler: $*" >&2
    exit 1
}

for cmd in yt-dlp mpv fzf; do
    command -v "$cmd" >/dev/null 2>&1 || die "$cmd ist nicht installiert."
done

# cpu.lua liegt neben dem Skript (Repo) oder im Datenverzeichnis (installiert)
SCRIPT_DIR=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
CPU_LUA=""
for f in "$SCRIPT_DIR/cpu.lua" "${XDG_DATA_HOME:-$HOME/.local/share}/youtube-mpv/cpu.lua"; do
    if [[ -f $f ]]; then
        CPU_LUA=$f
        break
    fi
done

TMP=$(mktemp -d) || die "Temporäres Verzeichnis konnte nicht angelegt werden."
trap 'rm -rf -- "$TMP"' EXIT
ERR="$TMP/yt-dlp.err"
LOG="$TMP/mpv.log"

menu() {
    fzf --no-multi --reverse --border "$@"
}

search() {
    yt-dlp --flat-playlist --no-warnings \
        --print $'%(id)s\t%(title)s' \
        "ytsearch$SEARCH_RESULTS:$QUERY" 2>"$ERR"
}

# Ausgabe: eine Zeile pro Höhe/FPS, z. B. "1080p60fps", höchste zuerst.
# Liest die Metadaten als JSON statt der Tabelle von "yt-dlp -F".
get_qualities() {
    yt-dlp --no-warnings --no-playlist --simulate \
        --print '%(formats.:.{height,fps,vcodec})j' \
        "$URL" 2>"$ERR" |
        grep -oE '\{[^{}]*\}' |
        awk '
            /"vcodec": "(none|av0?1)/ { next }
            !match($0, /"height": [0-9]+/) { next }
            {
                height = substr($0, RSTART + 10, RLENGTH - 10)
                fps = 0
                if (match($0, /"fps": [0-9.]+/))
                    fps = substr($0, RSTART + 7, RLENGTH - 7)
                printf "%d %.0f\n", height, fps
            }' |
        sort -k1,1nr -k2,2nr -u |
        awk '{ if ($2 > 0) print $1 "p" $2 "fps"; else print $1 "p" }'
}

select_quality() {
    printf '%s\n' "$AUTO" "$QUALITIES" |
        menu --height=60% --prompt="Videoqualität > "
}

build_format() {
    local quality=$1

    if [[ $quality == "$AUTO" ]]; then
        FORMAT="bv*${NO_AV1}+ba/b${NO_AV1}"
        return
    fi

    local height=${quality%%p*}
    local fps=${quality#*p}
    fps=${fps%fps}

    local exact="[height=$height]"
    if [[ -n $fps ]]; then
        exact+="[fps>$((fps - 1))][fps<$((fps + 1))]"
    fi

    # 1. genau die Auswahl, 2. das Beste darunter, 3. fertiger Stream darunter
    FORMAT="bv*${exact}${NO_AV1}+ba"
    FORMAT+="/bv*[height<=$height]${NO_AV1}+ba"
    FORMAT+="/b[height<=$height]${NO_AV1}"
}

play() {
    local args=(
        --script-opts-append="ytdl_hook-ytdl_path=$(command -v yt-dlp)"
        --ytdl-format="$FORMAT"
        --osd-level=1
        --osd-font-size=22
        --term-status-msg=
        --log-file="$LOG"
    )
    [[ -n $CPU_LUA ]] && args+=(--script="$CPU_LUA")

    : >"$LOG"
    mpv "${args[@]}" -- "$URL"
}

show_yt_dlp_error() {
    grep -E '^ERROR' "$ERR" | tail -n 3 >&2
    echo "Tipp: yt-dlp aktualisieren. YouTube ändert sich häufig." >&2
}

# --- Suche ---------------------------------------------------------------

QUERY="$*"

if [[ -z $QUERY ]]; then
    read -rp "YouTube-Suche: " QUERY || exit 0
fi

[[ -z ${QUERY//[[:space:]]/} ]] && exit 0

# Erst suchen, dann das Menü öffnen: so bleiben Fehlermeldungen sichtbar
echo "Suche..."

if ! RESULTS=$(search); then
    show_yt_dlp_error
    die "Suche fehlgeschlagen."
fi

if [[ -z $RESULTS ]]; then
    echo "Keine Treffer."
    exit 0
fi

VIDEO=$(printf '%s\n' "$RESULTS" |
    menu --height=80% --prompt="YouTube > " \
        --delimiter=$'\t' --with-nth=2..) || exit 0

[[ -z $VIDEO ]] && exit 0

ID=${VIDEO%%$'\t'*}
[[ $ID =~ ^[A-Za-z0-9_-]{11}$ ]] || die "Ungültige Video-ID: $ID"

URL="https://www.youtube.com/watch?v=$ID"

# --- Qualität und Wiedergabe ---------------------------------------------

echo "Ermittle verfügbare Videoqualitäten..."

if ! QUALITIES=$(get_qualities) || [[ -z $QUALITIES ]]; then
    show_yt_dlp_error
    die "Keine abspielbaren Videoqualitäten gefunden."
fi

while true; do
    QUALITY=$(select_quality) || exit 0
    [[ -z $QUALITY ]] && exit 0

    build_format "$QUALITY"

    echo
    echo "Starte Wiedergabe: $QUALITY"
    echo

    play
    STATUS=$?

    # mpv: 0 = normal beendet, 4 = Strg+C, 2/3 = Datei nicht abspielbar
    (( STATUS == 4 )) && exit "$STATUS"

    if grep -qi 'HTTP error 403' "$LOG"; then
        REASON="YouTube hat den Stream abgelehnt (HTTP 403)."
    elif (( STATUS == 2 || STATUS == 3 )); then
        REASON="Stream konnte nicht abgespielt werden."
    else
        exit "$STATUS"
    fi

    echo
    echo "$REASON"
    echo "Bitte andere Qualität wählen (ESC beendet)."
    sleep 2
done
