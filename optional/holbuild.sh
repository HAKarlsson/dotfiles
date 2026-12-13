#!/usr/bin/env bash
# Build the latest holbuild, the HOL4 build tool, in ~/.local/src/holbuild and
# link it into ~/.local/bin. Rebuilds only when upstream has new commits.
# Needs Poly/ML (optional/polyml.sh).
set -euo pipefail

src_dir="$HOME/.local/src/holbuild"
bin_dir="$HOME/.local/bin"
export PATH="$bin_dir:$PATH"

if ! command -v polyc >/dev/null 2>&1; then
    printf 'Poly/ML is required; run optional/polyml.sh first.\n' >&2
    exit 1
fi

if [[ ! -d "$src_dir/.git" ]]; then
    mkdir -p -- "$(dirname -- "$src_dir")"
    git clone https://github.com/HOL-Theorem-Prover/holbuild.git "$src_dir"
fi

git -C "$src_dir" fetch origin
git -C "$src_dir" remote set-head origin --auto >/dev/null
latest="$(git -C "$src_dir" rev-parse origin/HEAD)"

if [[ "$(git -C "$src_dir" rev-parse HEAD)" != "$latest" ]] \
    || [[ ! -x "$src_dir/bin/holbuild" ]]; then
    git -C "$src_dir" checkout --quiet --detach "$latest"
    git -C "$src_dir" clean -fdxq
    make -C "$src_dir"
fi

mkdir -p -- "$bin_dir"
ln -sfn -- "$src_dir/bin/holbuild" "$bin_dir/holbuild"
printf 'holbuild %s at %s\n' "$(git -C "$src_dir" log -1 --format='%h (%cs)')" "$bin_dir/holbuild"
