#!/usr/bin/env bash
# Toggle wlsunset at 4500K.
set -euo pipefail

if pgrep -x wlsunset >/dev/null; then
    pkill -x wlsunset
    notify-send "Night light" "Off" 2>/dev/null || true
else
    setsid wlsunset -t 4500 -T 6500 >/dev/null 2>&1 &
    notify-send "Night light" "On (4500K)" 2>/dev/null || true
fi
