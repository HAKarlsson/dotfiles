#!/usr/bin/env bash
# Replace Debian's firefox-esr with Firefox from Flathub (system-wide) and
# make it the default web browser. Skipped when not run inside a GNOME session.
set -euo pipefail

app=org.mozilla.firefox

if [[ "${XDG_CURRENT_DESKTOP-}" != *GNOME* ]] || [[ -z "${DBUS_SESSION_BUS_ADDRESS-}" ]]; then
    printf 'Not in a GNOME session; skipping Firefox.\n' >&2
    exit 0
fi

missing=()
for package in flatpak xdg-utils; do
    if ! status="$(dpkg-query --show --showformat='${Status}' "$package" 2>/dev/null)" \
        || [[ "$status" != "install ok installed" ]]; then
        missing+=("$package")
    fi
done
if (( ${#missing[@]} > 0 )); then
    sudo apt update
    sudo apt install --yes "${missing[@]}"
fi

if ! flatpak remotes --system --columns=name | grep -qx flathub; then
    sudo flatpak remote-add --system --if-not-exists flathub \
        https://dl.flathub.org/repo/flathub.flatpakrepo
fi

if ! flatpak info --system "$app" >/dev/null 2>&1; then
    sudo flatpak install --system --noninteractive flathub "$app"
fi

# gnome-core only recommends a browser, so removing firefox-esr removes nothing else.
if status="$(dpkg-query --show --showformat='${Status}' firefox-esr 2>/dev/null)" \
    && [[ "$status" == "install ok installed" ]]; then
    sudo apt purge --yes firefox-esr
fi

# Flatpak's exports are only added to XDG_DATA_DIRS at the next login.
export XDG_DATA_DIRS="/var/lib/flatpak/exports/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
if [[ "$(xdg-settings get default-web-browser 2>/dev/null)" != "$app.desktop" ]]; then
    xdg-settings set default-web-browser "$app.desktop"
    printf 'Set %s as the default web browser\n' "$app"
fi

# Keep Flatpaks updated (GNOME Software no longer runs in the background).
systemctl --user daemon-reload
systemctl --user enable --now flatpak-update.timer
