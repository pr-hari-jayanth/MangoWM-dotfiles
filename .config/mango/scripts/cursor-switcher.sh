#!/usr/bin/env bash
# Cursor picker. Usage: cursor-switcher.sh [menu|size|apply|status]

set -euo pipefail

C="${XDG_CONFIG_HOME:-$HOME/.config}"
CONF="$C/mango/cursor.conf"
ENV_FILE="$C/environment.d/cursor.conf"
XSD="$C/xsettingsd/xsettingsd.conf"
SIZES=(16 24 30 32 40 48 64)
ROFI_STYLE='window {width: 320px; location: center; anchor: center;} inputbar {spacing: 0; padding: 6px 0; children: [textbox-search, entry];} listview {lines: 12; spacing: 0; padding: 0; columns: 1;} element {padding: 0; orientation: vertical;} element-text {padding: 8px 0; horizontal-align: 0.5;} element-icon {size: 0px;} message {padding: 6px 0;} textbox {horizontal-align: 0.5;} entry {horizontal-align: 0.5;} textbox-search {horizontal-align: 0.5;}'

conf_get() { sed -n "s/^$1=//p" "$CONF" 2>/dev/null | head -1 || true; }

conf_set() {
    local key="$1" val="$2"
    mkdir -p "$(dirname "$CONF")"
    touch "$CONF"
    if grep -q "^$key=" "$CONF"; then
        sed -i "s|^$key=.*|$key=$val|" "$CONF"
    else
        printf '%s=%s\n' "$key" "$val" >> "$CONF"
    fi
}

theme_exists() {
    [[ -d "$HOME/.local/share/icons/$1/cursors" || -d "$HOME/.icons/$1/cursors" || -d "/usr/share/icons/$1/cursors" ]]
}

available_themes() {
    local base d
    for base in "$HOME/.local/share/icons" "$HOME/.icons" /usr/share/icons; do
        [[ -d $base ]] || continue
        for d in "$base"/*/cursors; do
            [[ -d $d ]] && basename "$(dirname "$d")"
        done
    done | sort -u | grep -vxE 'hicolor|default|locolor'
}

display_name() {
    local n="${1//[-_]/ }" out="" tok
    local -a words
    [[ $1 == windowscurmodern ]] && { echo "Windows Modern"; return; }
    read -ra words <<< "$n"
    for tok in "${words[@]}"; do
        case "${tok,,}" in
            cursor|cursors) continue ;;
            macos) out+=" macOS" ;;
            *) out+=" ${tok^}" ;;
        esac
    done
    printf '%s\n' "${out# }"
}

cursor_pairs() {
    local r
    while IFS= read -r r; do
        printf '%s\t%s\n' "$(display_name "$r")" "$r"
    done < <(available_themes) | sort -f -t $'\t' -k1,1
}

apply_cursor() {
    local theme="$1" size="$2" f
    if ! theme_exists "$theme"; then
        notify-send -u critical "Cursor" "Theme not installed: $theme" 2>/dev/null || true
        return 1
    fi
    size=$(printf '%s' "$size" | tr -cd '0-9')
    size=${size:-30}

    conf_set cursor_theme "$theme"
    conf_set cursor_size "$size"

    gsettings set org.gnome.desktop.interface cursor-theme "$theme" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-size "$size" 2>/dev/null || true

    for f in "$C/gtk-3.0/settings.ini" "$C/gtk-4.0/settings.ini"; do
        [[ -f $f ]] || continue
        if grep -q '^gtk-cursor-theme-name=' "$f"; then
            sed -i "s|^gtk-cursor-theme-name=.*|gtk-cursor-theme-name=$theme|" "$f"
        else
            printf 'gtk-cursor-theme-name=%s\n' "$theme" >> "$f"
        fi
        if grep -q '^gtk-cursor-theme-size=' "$f"; then
            sed -i "s|^gtk-cursor-theme-size=.*|gtk-cursor-theme-size=$size|" "$f"
        else
            printf 'gtk-cursor-theme-size=%s\n' "$size" >> "$f"
        fi
    done

    if [[ -f $XSD ]]; then
        if grep -q '^Gtk/CursorThemeName ' "$XSD"; then
            sed -i "s|^Gtk/CursorThemeName .*|Gtk/CursorThemeName \"$theme\"|" "$XSD"
        else
            printf 'Gtk/CursorThemeName "%s"\n' "$theme" >> "$XSD"
        fi
        if grep -q '^Gtk/CursorThemeSize ' "$XSD"; then
            sed -i "s|^Gtk/CursorThemeSize .*|Gtk/CursorThemeSize $size|" "$XSD"
        else
            printf 'Gtk/CursorThemeSize %s\n' "$size" >> "$XSD"
        fi
        pkill -x xsettingsd 2>/dev/null || true
        setsid xsettingsd >/dev/null 2>&1 &
    fi

    mkdir -p "$(dirname "$ENV_FILE")"
    printf 'XCURSOR_THEME=%s\nXCURSOR_SIZE=%s\n' "$theme" "$size" > "$ENV_FILE"
}

apply_saved() {
    local theme size
    theme=$(conf_get cursor_theme)
    size=$(conf_get cursor_size)
    theme=${theme:-$(cursor_pairs | head -n1 | cut -f2)}
    apply_cursor "$theme" "${size:-30}"
}

show_status() {
    local theme size
    theme=$(conf_get cursor_theme)
    size=$(conf_get cursor_size)
    [[ -n $theme ]] && printf 'cursor : %s [%s]\n' "$(display_name "$theme")" "$theme" || echo "cursor : <unset>"
    printf 'size   : %s\n' "${size:-<unset>}"
}

pick_with_rofi() {
    local prompt="$1" message="$2" lines="$3" selection="$4"
    local -a extra=()
    [[ -n $selection ]] && extra=(-select "$selection")
    rofi -dmenu -p "$prompt" -mesg "$message" "${extra[@]}" -no-custom \
        -theme-str "${ROFI_STYLE/lines: 12/lines: $lines}"
}

menu_cursor() {
    local pairs pick raw theme size current_size
    local current current_display

    pairs=$(cursor_pairs)
    if [[ -z $pairs ]]; then
        notify-send -u critical "Cursor" "No cursor themes installed" 2>/dev/null || true
        exit 1
    fi

    current=$(conf_get cursor_theme)
    current_display=""
    [[ -n $current ]] && current_display=$(display_name "$current")

    pick=$(cut -f1 <<< "$pairs" | pick_with_rofi "Cursor" "Current: ${current_display:-none}" 12 "$current_display")
    [[ -n $pick ]] || exit 0

    raw=$(awk -F'\t' -v name="$pick" '$1 == name { print $2; exit }' <<< "$pairs")
    [[ -n $raw ]] || exit 1

    current_size=$(conf_get cursor_size)
    size=$(printf '%s\n' "${SIZES[@]}" | pick_with_rofi "Size" "$pick" "${#SIZES[@]}" "$current_size")
    size=${size:-${current_size:-30}}

    apply_cursor "$raw" "$size"
    notify-send "Cursor" "$pick · ${size}px" 2>/dev/null || true
}

menu_size() {
    local theme size pick
    theme=$(conf_get cursor_theme)
    theme=${theme:-$(cursor_pairs | head -n1 | cut -f2)}
    size=$(conf_get cursor_size)
    size=${size:-30}
    pick=$(printf '%s\n' "${SIZES[@]}" | pick_with_rofi "Size" "Current: ${size}px" "${#SIZES[@]}" "$size")
    [[ -n $pick ]] || exit 0
    apply_cursor "$theme" "$pick"
    notify-send "Cursor" "Size ${pick}px" 2>/dev/null || true
}

case "${1:-menu}" in
    menu) menu_cursor ;;
    size) menu_size ;;
    apply|sync) apply_saved ;;
    status) show_status ;;
    *)
        echo "usage: $(basename "$0") [menu|size|apply|status]" >&2
        exit 2
        ;;
esac
