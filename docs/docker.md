# Docker

`optional/docker.sh` adds Docker's apt repository (checking the key
fingerprint), installs Docker CE, disables the rootful daemon and sets Docker
up rootless, as a systemd user service.

Once rootless Docker is installed, the Bash configuration sets `DOCKER_HOST` to
its per-user socket.
