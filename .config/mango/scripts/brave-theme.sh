#!/usr/bin/env bash
# Point Brave at the system GTK theme and JetBrainsMono Nerd Font.
# Usage: brave-theme.sh <font_name> [dark|light]
set -euo pipefail

prefs="${XDG_CONFIG_HOME:-$HOME/.config}/BraveSoftware/Brave-Origin/Default/Preferences"
font="${1:-}"
mode="${2:-dark}"

if [[ -z $font ]]; then
    echo "usage: $(basename "$0") <font_name> [dark|light]" >&2
    exit 2
fi
if [[ ! -f $prefs ]]; then
    echo "Brave preferences not found: $prefs" >&2
    exit 1
fi

python3 - "$prefs" "$font" "$mode" <<'PY'
import json
import os
import sys

path, font, mode = sys.argv[1:4]
with open(path, encoding="utf-8") as fh:
    prefs = json.load(fh)

theme = prefs.setdefault("extensions", {}).setdefault("theme", {})
theme.update(id="", system_theme=1, use_system=True)

browser_theme = prefs.setdefault("browser", {}).setdefault("theme", {})
browser_theme["color_scheme2"] = 0 if mode == "light" else 2
browser_theme["follows_system_colors"] = True

webprefs = prefs.setdefault("webkit", {}).setdefault("webprefs", {})
fonts = webprefs.setdefault("fonts", {})
fonts.pop("Zyyy", None)
for family in ("standard", "fixed", "serif", "sansserif", "cursive", "fantasy"):
    fonts.setdefault(family, {})["Zyyy"] = font
webprefs["default_font_size"] = 16
webprefs["default_fixed_font_size"] = 15

tmp = path + ".tmp"
with open(tmp, "w", encoding="utf-8") as fh:
    json.dump(prefs, fh, separators=(",", ":"))
os.replace(tmp, path)
PY
