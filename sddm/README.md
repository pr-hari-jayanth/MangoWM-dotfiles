# SDDM

This MangoWM config uses [SilentSDDM](https://github.com/uiriansan/SilentSDDM)
with its Catppuccin Mocha preset. `silent-mocha.patch` selects that preset,
keeps the password field compact, and caps automatic HiDPI scaling at 1.0 so
the greeter stays balanced across the laptop panel and external monitor.

## Apply the config

Clone SilentSDDM, apply this repo's patch, and preview the theme:

```sh
git clone -b main --depth=1 https://github.com/uiriansan/SilentSDDM ~/SilentSDDM-config
cd ~/SilentSDDM-config
git apply ~/dotfiles/sddm/silent-mocha.patch
QT_IM_MODULE=qtvirtualkeyboard QML2_IMPORT_PATH="$PWD/components/" sddm-greeter-qt6 --test-mode --theme "$PWD"
```

Close the preview window when you are done. If the layout looks right, copy
the patched theme into SDDM:

```sh
sudo install -d /usr/share/sddm/themes/silent
sudo cp -a ./. /usr/share/sddm/themes/silent/
sudo cp -a fonts/redhat fonts/redhat-vf /usr/share/fonts/
```

Set `Current=silent` in an SDDM `[Theme]` section. SilentSDDM also requires
`InputMethod=qtvirtualkeyboard` and
`GreeterEnvironment=QML2_IMPORT_PATH=/usr/share/sddm/themes/silent/components/,QT_IM_MODULE=qtvirtualkeyboard`
under `[General]`. Restart SDDM after applying changes; that ends the current
graphical session.

The patch contains only local changes to upstream files. SilentSDDM is
licensed under GPL-3.0-or-later; see its repository for the complete source
and license.
