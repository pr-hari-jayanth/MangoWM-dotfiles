#!/usr/bin/env bash
# Weather glyph for the Waybar custom/weather module.
set -uo pipefail

icon=$("$(dirname "$0")/weather-icon" 2>/dev/null)

if [[ -n $icon ]]; then
    icon=$(printf '%s' "$icon" | sed 's/["\\]/\\&/g')
    printf '{"text":"%s"}\n' "$icon"
else
    printf '{"text":"","class":"unavailable"}\n'
fi
