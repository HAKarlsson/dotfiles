#!/usr/bin/env bash
# Install the texlab LaTeX language server from a pinned, checksummed release.
set -euo pipefail

TEXLAB_VERSION="v5.26.0"
TEXLAB_SHA256="8697bd5e479d4584b14b7eed5c320c80ec4e1d91ebefbb6801e6bf38e9971300"
bin="$HOME/.local/bin/texlab"

if [[ "$(uname -m)" != "x86_64" ]]; then
    printf 'texlab.sh only supports x86_64; skipping.\n' >&2
    exit 0
fi

if [[ -x "$bin" ]] && [[ "$("$bin" --version)" == "texlab ${TEXLAB_VERSION#v}" ]]; then
    exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

curl --fail --location --silent --show-error \
    --output "$tmp/texlab.tar.gz" \
    "https://github.com/latex-lsp/texlab/releases/download/$TEXLAB_VERSION/texlab-x86_64-linux.tar.gz"
printf '%s  %s\n' "$TEXLAB_SHA256" "$tmp/texlab.tar.gz" | sha256sum --check --quiet
tar -xzf "$tmp/texlab.tar.gz" -C "$tmp" texlab

mkdir -p -- "$(dirname -- "$bin")"
install -m 0755 "$tmp/texlab" "$bin"
printf 'Installed %s at %s\n' "$("$bin" --version)" "$bin"
