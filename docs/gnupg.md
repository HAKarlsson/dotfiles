# GnuPG and SSH

`scripts/gpg.sh` downloads the public key from keys.openpgp.org, checks its
fingerprint against the one in the script and imports it. Importing again
merges updates into a key already in the keyring. It needs an internet
connection.

gpg-agent is the SSH agent for the whole session (set in
`~/.config/environment.d`). The script masks GNOME's and OpenSSH's agents, and
GNOME Keyring's SSH agent is disabled in `~/.config/autostart`.

Smartcards are supported through pcscd and scdaemon; pinentry runs in the
terminal.
