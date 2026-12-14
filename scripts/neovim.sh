#!/usr/bin/env bash
# Build and install Neovim from source at a pinned tag into ~/.local.
# Debian's Neovim is too old for the built-in vim.pack plugin manager.
# The tag is in manifest.
set -euo pipefail

manifest="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/manifest"
# Print a value from manifest.
pin() { sed -n "s/^$1=//p" "$manifest"; }
NEOVIM_VERSION="${NEOVIM_VERSION:-$(pin NEOVIM_VERSION)}"
prefix="$HOME/.local"
src_dir="$HOME/.local/src/neovim"
nvim="$prefix/bin/nvim"

if [[ -x "$nvim" ]] && [[ "$("$nvim" --version | head -n 1)" == "NVIM $NEOVIM_VERSION" ]]; then
    exit 0
fi

build_deps=(build-essential cmake curl gettext git ninja-build)
missing=()
for package in "${build_deps[@]}"; do
    if ! status="$(dpkg-query --show --showformat='${Status}' "$package" 2>/dev/null)" \
        || [[ "$status" != "install ok installed" ]]; then
        missing+=("$package")
    fi
done
if (( ${#missing[@]} > 0 )); then
    sudo apt update
    sudo apt install --yes "${missing[@]}"
fi

if [[ ! -d "$src_dir/.git" ]]; then
    mkdir -p -- "$(dirname -- "$src_dir")"
    git clone --filter=blob:none https://github.com/neovim/neovim.git "$src_dir"
fi

git -C "$src_dir" fetch --tags --force origin
git -C "$src_dir" checkout --detach "refs/tags/$NEOVIM_VERSION"

# A stale build directory from another version can break the build.
make -C "$src_dir" distclean
make -C "$src_dir" CMAKE_BUILD_TYPE=Release CMAKE_INSTALL_PREFIX="$prefix"
make -C "$src_dir" install

printf 'Installed %s at %s\n' "$("$nvim" --version | head -n 1)" "$nvim"
