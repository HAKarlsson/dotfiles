# Backups

```sh
bash optional/restic.sh
```

`optional/restic.sh` sets up daily [restic](https://restic.net) backups of `~`
to Scaleway Object Storage. Run it in a terminal inside the desktop session,
and again to change the settings. It:

1. installs restic;
2. asks for the bucket, region, Scaleway API key and repository password;
3. stores the secrets in GNOME Keyring;
4. creates the repository if needed;
5. enables `restic-backup.timer`.

The bucket and region are kept in `~/.config/restic/repository`, outside the
repository. Caches and rebuildable data listed in `~/.config/restic/excludes`
are skipped.

> [!IMPORTANT]
> Keep the repository password and API key in a password manager too, or the
> backups cannot be restored on another machine.

## The `backup` command

`backup` runs a backup and then forgets old snapshots, following the retention
policy in `dot-local/bin/backup`. With arguments it runs restic against the
repository:

```sh
backup snapshots
backup restore latest --target ~/restore
```

## Schedule

The timer runs daily and, when the laptop was off or asleep, at the next login.
Each run waits for a network connection, and a failed run is retried; a desktop
notification appears when all tries fail. The timings are in
`dot-config/systemd/user/restic-backup.service`.
