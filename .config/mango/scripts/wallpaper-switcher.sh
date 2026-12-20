#!/usr/bin/env bash
# Cycle to the next wallpaper in the current wallpaper directory.
set -euo pipefail

cache="${XDG_CACHE_HOME:-$HOME/.cache}"
dir=$(cat "$cache/current-wallpaper-dir" 2>/dev/null || true)
[[ -d $dir ]] || dir="$HOME/Pictures/wallpapers"

mapfile -t walls < <(find "$dir" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' \) 2>/dev/null | sort)
if ((${#walls[@]} == 0)); then
    notify-send "Wallpaper" "No wallpapers in $dir"
    exit 1
fi

current=$(cat "$cache/current-wallpaper" 2>/dev/null || true)
next=${walls[0]}
for i in "${!walls[@]}"; do
    if [[ ${walls[$i]} == "$current" ]]; then
        next=${walls[$(( (i + 1) % ${#walls[@]} ))]}
        break
    fi
done

printf '%s\n' "$next" > "$cache/current-wallpaper"
pkill -x swaybg 2>/dev/null || true
setsid swaybg -i "$next" -m fill >/dev/null 2>&1 &
notify-send "Wallpaper" "$(basename "$next")"
