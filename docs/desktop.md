# Desktop

The scripts here do nothing outside a GNOME session.

## GNOME

`scripts/gnome.sh` sets keyboard shortcuts:

| Shortcut | Action |
|---|---|
| Super+1–9 | Switch to that workspace |
| Super+Shift+1–9 | Move the active window to that workspace |
| Super+Return | Open the terminal (`x-terminal-emulator`) |
| Super+W | Open the default web browser |

GNOME's own Super+number application shortcuts are turned off. The number of
workspaces is fixed; override it with `GNOME_WORKSPACES=N`. Other custom
shortcuts are kept, except ones also bound to Super+Return.

## Alacritty

`scripts/gnome.sh` installs Alacritty if it is missing and selects it as
`x-terminal-emulator` with `update-alternatives`. Its configuration is in
`dot-config/alacritty`.

`scripts/fonts.sh` installs the Source Code Pro font it uses (checksum
verified) into `~/.local/share/fonts`. Debian does not package it.

## Firefox

`scripts/firefox.sh` installs Flatpak, adds the Flathub remote, installs Firefox
from Flathub system-wide, removes Debian's `firefox-esr` and makes the Flatpak
Firefox the default web browser.

It also enables `flatpak-update.timer`, which updates Flatpaks daily, since
GNOME Software is kept from running in the background (`~/.config/autostart`).
