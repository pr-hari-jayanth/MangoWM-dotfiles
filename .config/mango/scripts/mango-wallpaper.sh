#!/bin/sh
# Start swaybg with the saved wallpaper, or the first image in the saved directory.
set -eu

cache="${XDG_CACHE_HOME:-$HOME/.cache}"
dir=$(cat "$cache/current-wallpaper-dir" 2>/dev/null || true)
[ -d "$dir" ] || dir="$HOME/Pictures/wallpapers"

wall=$(cat "$cache/current-wallpaper" 2>/dev/null || true)
if [ ! -f "$wall" ]; then
    wall=$(find "$dir" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' \) 2>/dev/null | sort | head -n 1)
fi
[ -n "$wall" ] && [ -f "$wall" ] || exit 0

pkill -x swaybg 2>/dev/null || true
exec swaybg -i "$wall" -m fill
