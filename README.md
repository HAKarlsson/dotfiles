# Dotfiles

Personal dotfiles for Debian. When rootless Docker is installed (see
`optional/docker.sh`), the Bash configuration sets `DOCKER_HOST` to its per-user
socket.

## Installation

Run the installer as your normal user with sudo access:

```sh
./install.sh
```

The installer first checks Debian's package database and runs `sudo apt update`
and `sudo apt install --yes` only if required packages are missing. It installs
tmux, fzf, ripgrep, wl-clipboard, Git, curl, CA certificates, Bash completion,
unzip, fontconfig, unattended-upgrades, and GnuPG with terminal pinentry and
PC/SC smartcard support. It turns on automatic updates by writing
`/etc/apt/apt.conf.d/20auto-upgrades` (with sudo) when that file is missing or
differs. If sudo is missing, install it as root and grant your user sudo access
before running the installer.

Keep the repository in its installed location: `dot-*` files are symlinked into
your home directory. Existing files at those paths are deleted and replaced by
the links, without a backup. Links into the repository whose file no longer
exists, for example after a file is removed from the repository, are deleted.

Application-specific setup lives in `scripts/` and runs after the dotfiles are
linked. GnuPG setup downloads the public key from keys.openpgp.org, checks that
its fingerprint is 9839E5ABAF9D8843EC9BDF2F95D4AD82935C1692 and imports it, which
also merges any updates into a key already in the keyring. It requires an
internet connection. gpg-agent is the SSH agent for the whole session
(`~/.config/environment.d`); the script masks GNOME's and OpenSSH's agents, and
GNOME Keyring's SSH agent is disabled in `~/.config/autostart`. Neovim is built from source
because Debian 13 ships Neovim 0.10, while the configuration uses the plugin
manager built into Neovim 0.12+ (`vim.pack`). `scripts/neovim.sh` installs the
build dependencies (build-essential, cmake, curl, gettext, Git, ninja-build), clones Neovim into `~/.local/src/neovim`, checks out the
pinned tag (`v0.13.0`; override with `NEOVIM_VERSION=vX.Y.Z`) and installs it
into `~/.local`. It does nothing if that version is already installed.
Plugins are downloaded on the first start of Neovim at the commits recorded in
`dot-config/nvim/nvim-pack-lock.json`; update them with
`:lua vim.pack.update()` and commit the changed lockfile.
`scripts/texlab.sh` installs the texlab LaTeX language server (pinned release,
checksum verified) into `~/.local/bin`. texlab builds LaTeX documents with
latexmk on save and opens the PDF in zathura; latexmk, a TeX distribution and
zathura are not installed by these scripts. The OCaml language server is used when
`ocamllsp` is on `PATH` (`opam install ocaml-lsp-server`). Undo history is kept in `~/.local/state/nvim/undo`.

`scripts/fonts.sh` installs the Source Code Pro font used by Alacritty (pinned
Adobe release, checksum verified) into `~/.local/share/fonts`.

`scripts/firefox.sh` installs Flatpak, adds the Flathub remote and installs
Firefox from Flathub system-wide, removes Debian's `firefox-esr` and makes the
Flatpak Firefox the default web browser. It also enables `flatpak-update.timer`,
which updates Flatpaks daily, since GNOME Software is kept from running in the
background (`~/.config/autostart`). Outside a GNOME session it does nothing.

`scripts/gnome.sh` sets GNOME keyboard shortcuts: Super+1–9 switches to that
workspace, Super+Shift+1–9 moves the active window there, Super+Return opens
`x-terminal-emulator` and Super+W opens the default web browser. Alacritty is
installed if missing and selected as `x-terminal-emulator` with
`update-alternatives`.
GNOME's own Super+number application shortcuts are turned off. Workspaces are
fixed at 4 (override with `GNOME_WORKSPACES=N`). Other custom shortcuts are kept,
except ones also bound to Super+Return. Outside a GNOME session the script does
nothing.

Scripts can also be run individually, for example:

```sh
bash scripts/packages.sh
bash scripts/neovim.sh
```

## Optional tools

Scripts in `optional/` are not run by the installer; run them when needed:

```sh
bash optional/docker.sh
bash optional/polyml.sh
bash optional/holbuild.sh
bash optional/restic.sh
```

- `docker.sh` adds Docker's apt repository (key fingerprint checked), installs
  Docker CE, disables the rootful daemon and sets Docker up rootless as a
  systemd user service.
- `polyml.sh` builds Poly/ML from source, pinned to `v5.9.2` (override with
  `POLYML_VERSION=vX.Y.Z`). The source is in `~/.local/src/polyml`, it is
  installed into `~/.local/opt/polyml` and its programs are linked into
  `~/.local/bin`.
- `holbuild.sh` builds the latest
  [holbuild](https://github.com/HOL-Theorem-Prover/holbuild) in
  `~/.local/src/holbuild` and links it into `~/.local/bin`. Run it again to
  update; it rebuilds only when there are new commits. It needs Poly/ML.
- `restic.sh` sets up daily [restic](https://restic.net) backups of `~` to
  Scaleway Object Storage. Run it in a terminal in the desktop session: it
  installs restic, asks for the bucket, region, Scaleway API key and repository
  password, stores the secrets in GNOME Keyring, creates the repository if
  needed and enables `restic-backup.timer`. The bucket and region are kept in
  `~/.config/restic/repository`, outside the repository. Caches and rebuildable
  data listed in `~/.config/restic/excludes` are skipped. Keep the repository
  password and API key in a password manager too, or the backups cannot be
  restored elsewhere.

  `backup` runs a backup and forgets old snapshots (7 daily, 4 weekly,
  12 monthly). With arguments it runs restic against the repository, for
  example `backup snapshots` or `backup restore latest --target ~/restore`.
  The timer runs daily and, when the laptop was off or asleep, at the next
  login. Each run waits up to 5 minutes for a network connection and a failed
  run is retried every 30 minutes; a desktop notification appears when all 4
  tries fail.
