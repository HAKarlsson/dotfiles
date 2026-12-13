#!/usr/bin/env bash
# Install the Source Code Pro font (used by Alacritty) from a pinned,
# checksummed Adobe release. Debian does not package it.
set -euo pipefail

SCP_VERSION="2.042R-u/1.062R-i/1.026R-vf"
SCP_ASSET="OTF-source-code-pro-2.042R-u_1.062R-i.zip"
SCP_SHA256="754a2e3ebb945ae905d720ac5896b3b34acc9546dd6551ef9536869788629dae"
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
