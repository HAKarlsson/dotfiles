#!/usr/bin/env bash
# Import the public key from keys.openpgp.org, after checking its fingerprint.
set -euo pipefail

fingerprint='9839E5ABAF9D8843EC9BDF2F95D4AD82935C1692'

gnupg_home="${GNUPGHOME:-"$HOME/.gnupg"}"
mkdir -p -- "$gnupg_home"
chmod 700 -- "$gnupg_home"

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

curl --fail --silent --show-error --location \
    --output "$tmp/key.asc" \
    "https://keys.openpgp.org/vks/v1/by-fingerprint/$fingerprint"

# Refuse anything other than exactly the expected primary key.
received="$(gpg --batch --with-colons --import-options show-only --import "$tmp/key.asc" \
    | awk -F: '$1 == "pub" { want = 1; next } want && $1 == "fpr" { print $10; want = 0 }')"
if [[ "$received" != "$fingerprint" ]]; then
    printf 'Downloaded key has fingerprint %s, expected %s; not importing.\n' \
        "${received:-none}" "$fingerprint" >&2
    exit 1
fi

gpg --batch --import "$tmp/key.asc"

# gpg-agent is the SSH agent. Debian enables GNOME's and OpenSSH's agents for
# all users (in /etc/systemd/user), so mask them for this user.
if systemctl --user show-environment >/dev/null 2>&1; then
    for unit in gcr-ssh-agent.socket gcr-ssh-agent.service ssh-agent.socket ssh-agent.service; do
        if systemctl --user cat "$unit" >/dev/null 2>&1 \
            && [[ "$(systemctl --user is-enabled "$unit" 2>/dev/null)" != masked ]]; then
            systemctl --user mask --now "$unit"
        fi
    done
fi
