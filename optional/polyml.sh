#!/usr/bin/env bash
# Build Poly/ML from source. Which repository and tag is set in manifest;
# "holbuild" there means the ones the installed holbuild release builds
# against (.github/actions/setup-polyml/action.yml in its checkout), so
# optional/holbuild.sh runs this script. The source is kept in
# ~/.local/src/polyml, the build is installed into ~/.local/opt/polyml and its
# programs are linked into ~/.local/bin.
set -euo pipefail

manifest="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/manifest"
# Print a value from manifest.
pin() { sed -n "s/^$1=//p" "$manifest"; }

holbuild_dir="$HOME/.local/src/holbuild"
action_file="$holbuild_dir/.github/actions/setup-polyml/action.yml"
src_dir="$HOME/.local/src/polyml"
prefix="$HOME/.local/opt/polyml"
stamp="$prefix/.source"
bin_dir="$HOME/.local/bin"

# Print the default of an input in holbuild's setup-polyml action.
holbuild_pin() {
    if [[ ! -f "$action_file" ]]; then
        printf 'No holbuild checkout to read the Poly/ML version from; run optional/holbuild.sh.\n' >&2
        exit 1
    fi
    awk -v input="$1" '
        $1 == input ":" { found = 1; next }
        found && $1 == "default:" { gsub(/[\047"]/, "", $2); print $2; exit }
    ' "$action_file"
}

POLYML_REPO="${POLYML_REPO:-$(pin POLYML_REPO)}"
POLYML_VERSION="${POLYML_VERSION:-$(pin POLYML_VERSION)}"
[[ "$POLYML_REPO" == holbuild ]] && POLYML_REPO="$(holbuild_pin polyml-repo)"
[[ "$POLYML_VERSION" == holbuild ]] && POLYML_VERSION="$(holbuild_pin polyml-tag)"
if [[ -z "$POLYML_REPO" || -z "$POLYML_VERSION" ]]; then
    printf 'Could not work out the Poly/ML repository and tag.\n' >&2
    exit 1
fi
source_id="$POLYML_REPO $POLYML_VERSION"

link_bins() {
    mkdir -p -- "$bin_dir"
    local program
    for program in "$prefix"/bin/*; do
        ln -sfn -- "$program" "$bin_dir/${program##*/}"
    done
}

# `poly -v` does not tell a fork's build from the release it is based on, so
# the installed repository and tag are recorded in a stamp file.
if [[ -x "$prefix/bin/poly" ]] && [[ -r "$stamp" ]] && [[ "$(<"$stamp")" == "$source_id" ]]; then
    link_bins
    printf 'Poly/ML %s is installed at %s\n' "$POLYML_VERSION" "$prefix"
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
    git clone "$POLYML_REPO" "$src_dir"
fi
git -C "$src_dir" remote set-url origin "$POLYML_REPO"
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
printf '%s\n' "$source_id" > "$stamp"
link_bins

printf 'Installed %s at %s\n' "$("$prefix/bin/poly" -v)" "$prefix"
