#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
backup="$HOME/.local/state/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

link() {
    local rel="$1" src="$repo/$1" dst="$HOME/$1"
    mkdir -p "$(dirname "$dst")"
    if [[ -e $dst && ! -L $dst ]]; then
        mkdir -p "$(dirname "$backup/$rel")"
        mv "$dst" "$backup/$rel"
    fi
    ln -sfn "$src" "$dst"
}

for rel in \
    .bashrc .bash_profile .zshrc .zshenv \
    .config/shell \
    .config/starship.toml \
    .config/alacritty .config/dunst .config/foot .config/kitty \
    .config/gtk-3.0 .config/gtk-4.0 \
    .config/mango .config/mpd .config/rmpc .config/rofi \
    .config/systemd/user/waybar-ws-bridge.service \
    .config/waybar .config/xsettingsd
do
    link "$rel"
done

mkdir -p "$HOME/.local/share/applications" "$HOME/.cache"

# Generate theme files imported by kitty, dunst, rofi and waybar.
"$repo/.config/mango/scripts/theme-switcher.sh" render >/dev/null 2>&1 || true
"$repo/.config/waybar/scripts/theme-sync" >/dev/null 2>&1 || true

echo "Linked dotfiles into $HOME"
[[ -d $backup ]] && echo "Previous files moved to $backup"
