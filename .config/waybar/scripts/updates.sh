#!/usr/bin/env bash
# Pending pacman updates as a Waybar JSON module.
set -uo pipefail

icon=$'\U000f06b0'
state="${XDG_RUNTIME_DIR:-/tmp}/waybar-updates"
cache="$state.count"
lock="$state.lock"

mkdir -p "$(dirname "$state")"
exec 9>"$lock"
flock -w 10 9

out=$(checkupdates 2>/dev/null)
rc=$?
if ((rc == 0)); then
    count=$(printf '%s' "$out" | grep -c .)
    printf '%s' "$count" >"$cache"
elif ((rc == 2)); then
    count=0
    printf '0' >"$cache"
else
    count=$(cat "$cache" 2>/dev/null || echo 0)
fi

flock -u 9

if ((count > 0)); then
    printf '{"text":"%s %s","class":"pending","tooltip":"%s pacman update(s) available"}\n' "$icon" "$count" "$count"
else
    printf '{"text":""}\n'
fi
