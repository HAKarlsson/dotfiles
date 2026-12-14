#!/usr/bin/env bash
# Build holbuild, the HOL4 build tool, in ~/.local/src/holbuild and link it
# into ~/.local/bin. Which release is set in manifest. Builds the Poly/ML it
# needs first (optional/polyml.sh). Rebuilds only when the release or Poly/ML
# changed.
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
manifest="$script_dir/../manifest"
# Print a value from manifest.
pin() { sed -n "s/^$1=//p" "$manifest"; }
HOLBUILD_VERSION="${HOLBUILD_VERSION:-$(pin HOLBUILD_VERSION)}"
src_dir="$HOME/.local/src/holbuild"
bin_dir="$HOME/.local/bin"
export PATH="$bin_dir:$PATH"

if [[ ! -d "$src_dir/.git" ]]; then
    mkdir -p -- "$(dirname -- "$src_dir")"
    git clone https://github.com/HOL-Theorem-Prover/holbuild.git "$src_dir"
fi

git -C "$src_dir" fetch --tags --force origin
if [[ "$HOLBUILD_VERSION" == latest ]]; then
    release="$(git -C "$src_dir" tag --list 'v*' --sort=-version:refname | head -n 1)"
else
    release="$HOLBUILD_VERSION"
fi
if [[ -z "$release" ]] || ! git -C "$src_dir" rev-parse --quiet --verify "refs/tags/$release" >/dev/null; then
    printf 'No holbuild release %s.\n' "${release:-tag found}" >&2
    exit 1
fi

changed=0
if [[ "$(git -C "$src_dir" rev-parse HEAD)" != "$(git -C "$src_dir" rev-parse "refs/tags/$release^{commit}")" ]]; then
    git -C "$src_dir" checkout --quiet --detach "refs/tags/$release"
    changed=1
fi

# The release pins its Poly/ML; build that one before holbuild.
bash "$script_dir/polyml.sh"
poly="$(readlink -f -- "$(command -v poly)")"

if (( changed )) || [[ ! -x "$src_dir/bin/holbuild" ]] \
    || [[ "$poly" -nt "$src_dir/bin/holbuild" ]]; then
    git -C "$src_dir" clean -fdxq
    make -C "$src_dir"
fi

mkdir -p -- "$bin_dir"
ln -sfn -- "$src_dir/bin/holbuild" "$bin_dir/holbuild"
printf '%s at %s\n' "$("$bin_dir/holbuild" --version)" "$bin_dir/holbuild"
