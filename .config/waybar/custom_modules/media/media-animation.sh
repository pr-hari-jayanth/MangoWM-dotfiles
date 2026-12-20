#!/usr/bin/env bash
# Playing/paused indicator for the Waybar media group.
set -uo pipefail

frames=("▂▄▆" "▄▂▆" "▄▆▂" "▆▄▂" "▆▂▄")

coproc WATCH {
    while :; do
        playerctl -F status 2>/dev/null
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

status=""
last=""
idx=0
while :; do
    tick=1
    [[ $status == Playing ]] && tick=0.25

    if IFS= read -r -t "$tick" -u "${WATCH[0]}" new_status; then
        status=$new_status
    fi

    case "$status" in
        Playing)
            idx=$(((idx + 1) % ${#frames[@]}))
            out=${frames[idx]}
            ;;
        Paused)
            out='󰏤'
            ;;
        *)
            out=''
            ;;
    esac

    if [[ $out != "$last" ]]; then
        printf '%s\n' "$out"
        last=$out
    fi
done
