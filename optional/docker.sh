#!/usr/bin/env bash
# Install Docker CE from Docker's apt repository and run it rootless, as a
# systemd user service. The Bash configuration sets DOCKER_HOST once
# dockerd-rootless.sh is installed.
set -euo pipefail

key_url='https://download.docker.com/linux/debian/gpg'
key_fingerprint='9DC858229FC7DD38854AE2D88D81803C0EBFCD88'
keyring=/etc/apt/keyrings/docker.asc
sources=/etc/apt/sources.list.d/docker.sources

if [[ ! -r "$keyring" ]]; then
    tmp="$(mktemp -d)"
    trap 'rm -rf -- "$tmp"' EXIT
    curl --fail --silent --show-error --location --output "$tmp/docker.asc" "$key_url"
    received="$(gpg --show-keys --with-colons "$tmp/docker.asc" \
        | awk -F: '$1 == "fpr" { print $10; exit }')"
    if [[ "$received" != "$key_fingerprint" ]]; then
        printf 'Docker key has fingerprint %s, expected %s.\n' \
            "${received:-none}" "$key_fingerprint" >&2
        exit 1
    fi
    sudo install -D -m 0644 "$tmp/docker.asc" "$keyring"
fi

if [[ ! -r "$sources" ]]; then
    . /etc/os-release
    printf '%s\n' \
        'Types: deb' \
        'URIs: https://download.docker.com/linux/debian' \
        "Suites: $VERSION_CODENAME" \
        'Components: stable' \
        "Architectures: $(dpkg --print-architecture)" \
        "Signed-By: $keyring" \
        | sudo tee "$sources" >/dev/null
    sudo apt update
fi

packages=(
    containerd.io
    dbus-user-session
    docker-buildx-plugin
    docker-ce
    docker-ce-cli
    docker-ce-rootless-extras
    docker-compose-plugin
    uidmap
)
missing=()
for package in "${packages[@]}"; do
    if ! status="$(dpkg-query --show --showformat='${Status}' "$package" 2>/dev/null)" \
        || [[ "$status" != "install ok installed" ]]; then
        missing+=("$package")
    fi
done
if (( ${#missing[@]} > 0 )); then
    sudo apt update
    sudo apt install --yes "${missing[@]}"
fi

# Rootless mode needs subordinate user and group IDs.
if ! grep -q "^$USER:" /etc/subuid || ! grep -q "^$USER:" /etc/subgid; then
    printf 'Add subordinate IDs for %s to /etc/subuid and /etc/subgid.\n' "$USER" >&2
    exit 1
fi

# The rootful daemon is not used.
if systemctl is-enabled --quiet docker.service 2>/dev/null \
    || systemctl is-enabled --quiet docker.socket 2>/dev/null \
    || systemctl is-active --quiet docker.service 2>/dev/null; then
    sudo systemctl disable --now docker.service docker.socket
    sudo rm -f /var/run/docker.sock
fi

if [[ ! -f "${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/docker.service" ]]; then
    dockerd-rootless-setuptool.sh install
fi
systemctl --user enable --now docker.service

printf 'Rootless Docker is running at unix://%s/docker.sock\n' "$XDG_RUNTIME_DIR"
