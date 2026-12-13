#!/usr/bin/env bash
set -euo pipefail

dotfiles_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

bash "$dotfiles_dir/scripts/packages.sh"

link_config() {
    local source="$1"
    local target="$2"

    mkdir -p -- "$(dirname -- "$target")"

    if [[ -L "$target" ]] && [[ "$(readlink -- "$target")" == "$source" ]]; then
        return
    fi

    if [[ -d "$target" && ! -L "$target" ]]; then
        printf 'Cannot link %s: it is a directory\n' "$target" >&2
        return 1
    fi
    if [[ -e "$target" || -L "$target" ]]; then
        rm -f -- "$target"
        printf 'Removed %s\n' "$target"
    fi

    ln -s -- "$source" "$target"
    printf 'Linked %s to %s\n' "$target" "$source"
}

for entry in "$dotfiles_dir"/dot-*; do
    [[ -e "$entry" ]] || continue

    name="${entry##*/dot-}"
    if [[ -d "$entry" ]]; then
        while IFS= read -r -d '' source; do
            relative_path="${source#"$entry"/}"
            link_config "$source" "$HOME/.$name/$relative_path"
        done < <(find "$entry" -type f -print0)
    elif [[ -f "$entry" ]]; then
        link_config "$entry" "$HOME/.$name"
    fi
done

# Remove links into this repository whose source no longer exists, e.g. after a
# file was deleted from the repository. Search one level deeper than the
# deepest dotfile, which also covers links to them such as systemd's
# timers.target.wants/ entries.
depth=1
while IFS= read -r -d '' source; do
    relative_path="${source#"$dotfiles_dir"/}"
    slashes="${relative_path//[^\/]/}"
    (( ${#slashes} + 1 > depth )) && depth=$(( ${#slashes} + 1 ))
done < <(find "$dotfiles_dir" -path "$dotfiles_dir/.git" -prune -o -path "$dotfiles_dir/dot-*" -type f -print0)
while IFS= read -r -d '' link; do
    rm -f -- "$link"
    printf 'Removed stale link %s\n' "$link"
done < <(find "$HOME" -maxdepth "$(( depth + 1 ))" -xtype l -lname "$dotfiles_dir/*" -print0 2>/dev/null)

for script in "$dotfiles_dir"/scripts/*.sh; do
    [[ "$script" == "$dotfiles_dir/scripts/packages.sh" ]] && continue
    bash "$script"
done
