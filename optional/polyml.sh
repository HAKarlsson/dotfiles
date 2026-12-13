#!/usr/bin/env bash
# Build Poly/ML from source at a pinned tag. The source is kept in
# ~/.local/src/polyml, the build is installed into ~/.local/opt/polyml and its
# programs are linked into ~/.local/bin.
set -euo pipefail

POLYML_VERSION="${POLYML_VERSION:-v5.9.2}"
src_dir="$HOME/.local/src/polyml"
prefix="$HOME/.local/opt/polyml"
bin_dir="$HOME/.local/bin"

link_bins() {
    mkdir -p -- "$bin_dir"
    local program
    for program in "$prefix"/bin/*; do
        ln -sfn -- "$program" "$bin_dir/${program##*/}"
    done
}

if [[ -x "$prefix/bin/poly" ]] \
    && [[ "$("$prefix/bin/poly" -v)" == "Poly/ML ${POLYML_VERSION#v} "* ]]; then
    link_bins
    exit 0
fi

build_deps=(build-essential git libffi-dev libgmp-dev)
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
    git clone https://github.com/polyml/polyml.git "$src_dir"
fi
git -C "$src_dir" fetch --tags --force origin
git -C "$src_dir" checkout --detach "refs/tags/$POLYML_VERSION"
git -C "$src_dir" clean -fdxq

(
    cd "$src_dir"
    ./configure --prefix="$prefix"
    make -j"$(nproc)"
)
rm -rf -- "$prefix"
make -C "$src_dir" install
link_bins

printf 'Installed %s at %s\n' "$("$prefix/bin/poly" -v)" "$prefix"
