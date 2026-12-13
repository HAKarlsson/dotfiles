#!/usr/bin/env bash
# GNOME keyboard shortcuts:
#   Super+1..9        switch to workspace 1..9
#   Super+Shift+1..9  move the active window to workspace 1..9
#   Super+Return      open x-terminal-emulator, set to Alacritty
#   Super+W           open the default web browser
# Skipped when not run inside a GNOME session.
set -euo pipefail

# Fixed number of workspaces; override with GNOME_WORKSPACES=N (at most 9).
GNOME_WORKSPACES="${GNOME_WORKSPACES:-4}"

if ! command -v gsettings >/dev/null 2>&1 \
    || [[ "${XDG_CURRENT_DESKTOP-}" != *GNOME* ]] \
    || [[ -z "${DBUS_SESSION_BUS_ADDRESS-}" ]]; then
    printf 'Not in a GNOME session; skipping GNOME settings.\n' >&2
    exit 0
fi

if ! status="$(dpkg-query --show --showformat='${Status}' alacritty 2>/dev/null)" \
    || [[ "$status" != "install ok installed" ]]; then
    sudo apt update
    sudo apt install --yes alacritty
fi

if [[ "$(readlink -f /etc/alternatives/x-terminal-emulator)" != /usr/bin/alacritty ]]; then
    sudo update-alternatives --set x-terminal-emulator /usr/bin/alacritty
fi

wm=org.gnome.desktop.wm.keybindings
shell=org.gnome.shell.keybindings
media=org.gnome.settings-daemon.plugins.media-keys

# Fixed workspaces, so that workspace N always exists.
gsettings set org.gnome.mutter dynamic-workspaces false
gsettings set org.gnome.desktop.wm.preferences num-workspaces "$GNOME_WORKSPACES"

for i in 1 2 3 4 5 6 7 8 9; do
    # GNOME binds Super+N to the Nth dash application by default.
    gsettings set "$shell" "switch-to-application-$i" "[]"
    gsettings set "$wm" "switch-to-workspace-$i" "['<Super>$i']"
    gsettings set "$wm" "move-to-workspace-$i" "['<Super><Shift>$i']"
done

gsettings set "$media" www "['<Super>w']"

# Terminal: a custom shortcut owned by these dotfiles. Other custom shortcuts
# are kept, except ones bound to Super+Return, which would conflict.
custom_schema="$media.custom-keybinding"
custom_root=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings
terminal_path="$custom_root/dotfiles-terminal/"

gsettings set "$custom_schema:$terminal_path" name 'Terminal'
gsettings set "$custom_schema:$terminal_path" command 'x-terminal-emulator'
gsettings set "$custom_schema:$terminal_path" binding '<Super>Return'

paths=()
while IFS= read -r path; do
    [[ -n "$path" && "$path" != "$terminal_path" ]] || continue
    if [[ "$(gsettings get "$custom_schema:$path" binding)" == "'<Super>Return'" ]]; then
        dconf reset -f "$path"
        printf 'Removed custom shortcut %s (also bound to Super+Return)\n' "$path"
        continue
    fi
    paths+=("$path")
done < <(gsettings get "$media" custom-keybindings | python3 -I -c '
import ast, sys
value = sys.stdin.read().strip().removeprefix("@as ")
print("\n".join(ast.literal_eval(value)))
')
paths+=("$terminal_path")

list=$(printf "'%s', " "${paths[@]}")
gsettings set "$media" custom-keybindings "[${list%, }]"
