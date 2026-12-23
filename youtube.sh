
#!/usr/bin/env bash

set -o pipefail

YTDLP="$(command -v yt-dlp)"
MPV="$(command -v mpv)"
FZF="$(command -v fzf)"

for cmd in yt-dlp mpv fzf; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "Fehler: $cmd ist nicht installiert."
        exit 1
    }
done

QUERY="$*"

if [[ -z "$QUERY" ]]; then
    read -rp "YouTube-Suche: " QUERY
fi

[[ -z "$QUERY" ]] && exit 0

VIDEO=$("$YTDLP" \
    --flat-playlist \
    --print "%(title)s [%(id)s]" \
    "ytsearch20:$QUERY" |
    "$FZF" --height=80% --reverse --border \
        --prompt="YouTube > ")

[[ -z "$VIDEO" ]] && exit 0

ID=$(echo "$VIDEO" | grep -oE '\[[^]]+\]$' | tr -d '[]')
[[ -z "$ID" ]] && exit 1

URL="https://www.youtube.com/watch?v=$ID"

echo "Ermittle verfügbare Videoqualitäten..."

get_qualities() {
    "$YTDLP" -F --no-warnings "$URL" 2>/dev/null |
    awk '
    $1 ~ /^[0-9]+$/ && $3 ~ /^[0-9]+x[0-9]+$/ {
        split($3, r, "x")
        height = r[2]
        fps = $4

        if (fps !~ /^[0-9]+([.][0-9]+)?$/)
            fps = 30

        printf "%dp%.0ffps\n", height, fps
    }' |
    sort -t'p' -k1,1nr -k2,2nr -u
}

QUALITIES=$(get_qualities)

if [[ -z "$QUALITIES" ]]; then
    echo "Keine Videoqualitäten gefunden."
    exit 1
fi

OPTIONS=$(printf '%s\n' \
    "Automatisch (beste Qualität)" \
    "$QUALITIES")

select_quality() {
    printf '%s\n' "$OPTIONS" |
        "$FZF" --height=60% --reverse --border \
        --prompt="Videoqualität > "
}

build_format() {
    local quality="$1"

    if [[ "$quality" == Automatisch* ]]; then
        FORMAT="bv*[vcodec!*=av01][vcodec!*=av1]+ba/b"
    else
        local height fps

        height=$(echo "$quality" | sed -E 's/^([0-9]+)p.*/\1/')
        fps=$(echo "$quality" | sed -E 's/^[0-9]+p([0-9]+)fps$/\1/')

        FORMAT="bv*[height=${height}][fps=${fps}][vcodec!*=av01][vcodec!*=av1]+ba/b[height=${height}][fps<=${fps}][vcodec!*=av01][vcodec!*=av1]/b"
    fi
}

QUALITY=$(select_quality)
[[ -z "$QUALITY" ]] && exit 0

build_format "$QUALITY"

while true; do

    TMPLOG=$(mktemp)

    echo
    echo "Starte Wiedergabe: $QUALITY"
    echo

    "$MPV" \
        --script-opts="ytdl_hook-ytdl_path=$YTDLP" \
        --osd-level=1 \
        --term-status-msg="" \
        --osd-font-size=22 \
        --ytdl-format="$FORMAT" \
        "$URL" 2>&1 | tee "$TMPLOG"

    MPV_STATUS=${PIPESTATUS[0]}

    if grep -qE 'HTTP error 403|HTTP Error 403|Failed to open' "$TMPLOG"; then

        rm -f "$TMPLOG"

        echo
        echo "YouTube-403: Stream konnte nicht geöffnet werden."
        echo "Bitte andere Qualität auswählen."

        sleep 2

        QUALITY=$(select_quality)
        [[ -z "$QUALITY" ]] && exit 0

        build_format "$QUALITY"

    else

        rm -f "$TMPLOG"
        exit "$MPV_STATUS"

    fi

done
