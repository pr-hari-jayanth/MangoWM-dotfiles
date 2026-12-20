#!/usr/bin/env bash
# Now-playing text for the Waybar media group (event-driven via playerctl).
set -uo pipefail

MAX_LEN="${WAYBAR_MEDIA_MAX_LEN:-30}"
fmt='{{title}} - {{artist}}'

coproc WATCH {
    while :; do
        playerctl -F metadata --format "$fmt" 2>/dev/null
        printf '\n'
        sleep 1
    done
}

cleanup() {
    trap - EXIT TERM INT HUP
    pkill -TERM -P "$WATCH_PID" 2>/dev/null || true
    kill "$WATCH_PID" 2>/dev/null || true
    wait "$WATCH_PID" 2>/dev/null || true
}
trap cleanup EXIT TERM INT HUP

last=""
while :; do
    line=""
    if IFS= read -r -t 0.5 -u "${WATCH[0]}" line; then
        text="${line% - }"
        text="${text# - }"
        if ((${#text} > MAX_LEN)); then
            text="${text:0:$MAX_LEN}…"
        fi
        if [[ $text != "$last" ]]; then
            printf '%s\n' "$text"
            last=$text
        fi
    else
        (( $? > 128 )) || sleep 0.2
    fi
done
