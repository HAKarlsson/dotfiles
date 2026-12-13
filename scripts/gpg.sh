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
