#!/usr/bin/env bash
# Install the Source Code Pro font (used by Alacritty) from a pinned,
# checksummed Adobe release (manifest). Debian does not package it.
set -euo pipefail

manifest="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/manifest"
# Print a value from manifest.
pin() { sed -n "s/^$1=//p" "$manifest"; }
SCP_VERSION="${SCP_VERSION:-$(pin SCP_VERSION)}"
SCP_ASSET="${SCP_ASSET:-$(pin SCP_ASSET)}"
SCP_SHA256="${SCP_SHA256:-$(pin SCP_SHA256)}"
font_dir="${XDG_DATA_HOME:-"$HOME/.local/share"}/fonts/SourceCodePro"
stamp="$font_dir/.version"

if [[ -r "$stamp" ]] && [[ "$(<"$stamp")" == "$SCP_VERSION" ]]; then
    exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

curl --fail --location --silent --show-error \
    --output "$tmp/font.zip" \
    "https://github.com/adobe-fonts/source-code-pro/releases/download/$SCP_VERSION/$SCP_ASSET"
printf '%s  %s\n' "$SCP_SHA256" "$tmp/font.zip" | sha256sum --check --quiet
unzip -q -j "$tmp/font.zip" 'OTF/*.otf' -d "$tmp/otf"

mkdir -p -- "$font_dir"
install -m 0644 "$tmp"/otf/*.otf "$font_dir"/
printf '%s\n' "$SCP_VERSION" > "$stamp"
fc-cache -f "$font_dir"
printf 'Installed Source Code Pro %s in %s\n' "$SCP_VERSION" "$font_dir"
