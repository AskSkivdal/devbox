---
name: docker-rootless
description: Set up, start, verify, and troubleshoot rootless Docker in this environment (no systemd). Use when running, building, or debugging containers with the docker CLI.
---

# Docker Rootless

This environment has no systemd, so the rootless Docker daemon is not auto-started
and has no cgroup limits. The `rootless` CLI context (created by the setup tool)
points the `docker` CLI at the rootless socket, so plain `docker` commands work.

## One-time setup

If `/home/dev/.docker/run/docker.sock` does not exist or the CLI context is missing:

```sh
/usr/bin/dockerd-rootless-setuptool.sh install --skip-iptables
```

`--skip-iptables` is required here (no iptables/nftables privileges). The tool
creates and selects the `rootless` CLI context.

## Start the daemon

systemd is absent, so start the daemon manually in the background:

```sh
export XDG_RUNTIME_DIR=/home/dev/.docker/run
export DOCKER_HOST=unix:///home/dev/.docker/run/docker.sock
mkdir -p "$XDG_RUNTIME_DIR"
setsid dockerd-rootless.sh --iptables=false >/tmp/opencode/dockerd-rootless.log 2>&1 &
```

Wait for `Daemon has completed initialization` / `API listen on ...docker.sock`
in the log, then verify. The daemon does not survive session end; restart it the
same way after a logout or reboot.

## Verify

```sh
docker version   # client and server should both report a version
docker info      # driver=fuse-overlayfs, cgroup=none is expected here
docker run --rm alpine:3.21 echo ok
```

If the daemon is not running, commands fail with
`Cannot connect to the Docker daemon`; check the log above first.

## Usage notes

- The `docker` CLI needs no env vars in normal shells (the `rootless` context
  carries the socket path). Set `XDG_RUNTIME_DIR` and `DOCKER_HOST` only when
  starting the daemon or debugging socket issues.
- Storage driver is `fuse-overlayfs` (overlay2 mounts are not permitted in this
  sandbox). This is normal; don't try to force overlay2.
- Cgroup driver is `none`: container `--memory`/`--cpus` limits are not
  enforced. Don't promise resource isolation.
- With `--iptables=false`, published ports (`-p`) and container-to-container
  networking may not work. Prefer `--network=host` or direct socket access.
- Images and containers live under `/home/dev/.local/share/docker`.

## Troubleshooting

- **Daemon won't start / stale socket**: remove `/home/dev/.docker/run/docker.sock`
  and any stale `rootlesskit` processes, then restart per "Start the daemon".
- **`failed to mount overlay: invalid argument`** in the log: expected; the daemon
  falls back to fuse-overlayfs automatically.
- **`Could not load necessary modules for IPSEC rules`** or nftables errors:
  expected with `--iptables=false`; harmless unless you need bridge networking.
- **Pull fails**: check network/DNS from the host first; rootless pulls use the
  same network as the shell.