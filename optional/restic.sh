#!/usr/bin/env bash
# Set up daily restic backups of ~ to Scaleway Object Storage (S3).
# Asks for the bucket, the Scaleway API keys and the repository password,
# stores the secrets in GNOME Keyring, creates the repository if needed and
# enables restic-backup.timer. Run it in a terminal inside the desktop session.
# Run it again to change the settings.
set -euo pipefail

config="${XDG_CONFIG_HOME:-$HOME/.config}/restic"
dotfiles_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"

if [[ ! -t 0 ]]; then
    printf 'Run this script in a terminal; it asks for secrets.\n' >&2
    exit 1
fi
if [[ -z "${DBUS_SESSION_BUS_ADDRESS-}" ]]; then
    printf 'Run this script inside the desktop session (GNOME Keyring is needed).\n' >&2
    exit 1
fi
if [[ ! -x "$HOME/.local/bin/backup" || ! -e "$config/excludes" ]]; then
    printf 'Run %s/install.sh first.\n' "$dotfiles_dir" >&2
    exit 1
fi

missing=()
for package in restic libsecret-tools; do
    if ! status="$(dpkg-query --show --showformat='${Status}' "$package" 2>/dev/null)" \
        || [[ "$status" != "install ok installed" ]]; then
        missing+=("$package")
    fi
done
if (( ${#missing[@]} > 0 )); then
    sudo apt update
    sudo apt install --yes "${missing[@]}"
fi

store() { # store KEY LABEL VALUE
    printf '%s' "$3" | secret-tool store --label="restic backup: $2" \
        service restic-backup key "$1"
}

# Repository location (not secret, kept outside the dotfiles).
bucket=''
region='fr-par'
if [[ -r "$config/repository" ]]; then
    # shellcheck source=/dev/null
    . "$config/repository"
    bucket="${RESTIC_REPOSITORY##*/}"
    region="$S3_REGION"
fi
read -rp "Scaleway bucket name [${bucket}]: " answer
bucket="${answer:-$bucket}"
read -rp "Scaleway region (fr-par, nl-ams, pl-waw) [${region}]: " answer
region="${answer:-$region}"
if [[ -z "$bucket" ]]; then
    printf 'A bucket name is required.\n' >&2
    exit 1
fi
mkdir -p -- "$config"
printf 'RESTIC_REPOSITORY=%q\nS3_REGION=%q\n' \
    "s3:https://s3.$region.scw.cloud/$bucket" "$region" > "$config/repository"

# Scaleway API key, from Scaleway console > IAM > API keys.
if secret-tool lookup service restic-backup key aws-access-key-id >/dev/null 2>&1; then
    read -rp 'Replace the stored Scaleway API key? [y/N]: ' answer
else
    answer=y
fi
if [[ "$answer" == [yY]* ]]; then
    read -rp 'Scaleway access key ID: ' access_key
    read -rsp 'Scaleway secret key: ' secret_key; echo
    store aws-access-key-id 'Scaleway access key ID' "$access_key"
    store aws-secret-access-key 'Scaleway secret key' "$secret_key"
fi

# Repository password.
if ! secret-tool lookup service restic-backup key password >/dev/null 2>&1; then
    printf 'Enter the repository password, or leave it empty to generate one.\n'
    read -rsp 'Repository password: ' password; echo
    if [[ -z "$password" ]]; then
        password="$(head -c 32 /dev/urandom | base64 | tr -d '=+/')"
        printf '\nGenerated repository password:\n\n    %s\n\n' "$password"
    else
        read -rsp 'Repeat the password: ' again; echo
        if [[ "$password" != "$again" ]]; then
            printf 'The passwords differ.\n' >&2
            exit 1
        fi
    fi
    store password 'repository password' "$password"
    printf 'Save the repository password and the Scaleway keys in your password\n'
    printf 'manager: without them the backups cannot be restored on another machine.\n'
    read -rp 'Press Enter once they are saved. '
fi

# Create the repository unless it exists (restic exits with 10 when it does not).
set +e
"$HOME/.local/bin/backup" cat config >/dev/null 2>"$config/.check-error"
status=$?
set -e
if (( status == 10 )); then
    "$HOME/.local/bin/backup" init
elif (( status != 0 )); then
    cat "$config/.check-error" >&2
    rm -f -- "$config/.check-error"
    printf 'Cannot open the repository; check the bucket, region and keys.\n' >&2
    exit 1
fi
rm -f -- "$config/.check-error"

systemctl --user daemon-reload
systemctl --user enable restic-backup.timer
systemctl --user start restic-backup.timer
printf '\nDaily backups are enabled. Start the first one now with:\n'
printf '    systemctl --user start restic-backup.service\n'
printf 'and follow it with: journalctl --user -fu restic-backup\n'
