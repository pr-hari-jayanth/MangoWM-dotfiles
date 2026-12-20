#!/usr/bin/env bash
# Elapsed / total time for the current track.
set -uo pipefail

out=$(playerctl metadata --format '{{duration(position)}}/{{duration(mpris:length)}}' 2>/dev/null)
[[ -z $out || $out == "0:00/0:00" ]] && exit 0
printf '%s' "$out"
