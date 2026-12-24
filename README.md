# dotfiles

My config files for Arch Linux on Wayland: MangoWM, Waybar, kitty, foot, Alacritty, dunst, rofi, MPD/rmpc, GTK, and shell setup.

## Install

```sh
git clone https://github.com/pr-hari-jayanth/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` links the files into place. If a real file already exists at one of those paths, it is moved to `~/.local/state/dotfiles-backup-*` before linking.

Enable the Waybar workspace bridge:

```sh
systemctl --user daemon-reload
systemctl --user enable --now waybar-ws-bridge.service
```

Log out and back in so the shell and GTK changes apply. If Waybar or dunst are not running, start them yourself.

The theme, cursor, wallpaper, and night-light scripts are in `~/.config/mango/scripts`.

## SDDM greeter

See [sddm/README.md](sddm/README.md) for the SilentSDDM Catppuccin Mocha
setup, preview, and install steps.
