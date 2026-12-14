#!/usr/bin/env bash
set -euo pipefail

packages=(
    bash-completion
    ca-certificates
    curl
    fontconfig
    fzf
    git
    gnupg
    libccid
    pcscd
    pinentry-curses
    ripgrep
    scdaemon
    shellcheck
    tmux
    unattended-upgrades
    unzip
    wl-clipboard
)
missing=()

for package in "${packages[@]}"; do
    if ! status="$(dpkg-query --show --showformat='${Status}' "$package" 2>/dev/null)" \
        || [[ "$status" != "install ok installed" ]]; then
        missing+=("$package")
    fi
done

if (( ${#missing[@]} > 0 )) && ! command -v sudo >/dev/null 2>&1; then
    printf 'sudo is required. As root, run: apt update && apt install sudo\n' >&2
    exit 1
fi

if (( ${#missing[@]} == 0 )); then
    printf 'All required Debian packages are already installed.\n'
else
    sudo apt update
    sudo apt install --yes "${missing[@]}"
fi

# Install security and stable updates automatically (unattended-upgrades is
# installed but does nothing until these are set).
auto_upgrades=/etc/apt/apt.conf.d/20auto-upgrades
auto_upgrades_content='APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";'
if [[ "$(cat "$auto_upgrades" 2>/dev/null)" != "$auto_upgrades_content" ]]; then
    printf '%s\n' "$auto_upgrades_content" | sudo tee "$auto_upgrades" >/dev/null
    printf 'Enabled automatic updates in %s\n' "$auto_upgrades"
fi
