# Proxy Mode

!!! note
    This article is based on the current WARP documentation, and WARP CLI commands may be changed by Cloudflare in the future. If you encounter any issues while following these instructions, please open an issue.

!!! warning
    UDP support is not available in the proxy mode of WARP.

!!! tip "Avoid watchdog restarts during setup"
    Switching WARP to proxy mode makes the default direct egress check report `warp=off` until `new-healthcheck.sh` is mounted, which triggers a supervisor restart after ~35 seconds. Set `EGRESS_FAIL_THRESHOLD=0` temporarily during setup (or mount `new-healthcheck.sh` immediately after running the two `warp-cli` commands below).

Use `docker exec -it warp bash` to get into the container and run the following commands:

```bash
warp-cli --accept-tos mode proxy
warp-cli --accept-tos proxy port 40000
```

Create a new healthcheck script `new-healthcheck.sh` with content:

```bash
#!/bin/bash
set -euo pipefail

trace_url="${WARP_TRACE_URL:-https://cloudflare.com/cdn-cgi/trace}"
trace_output="$(curl -fsS --max-time 4 --socks5-hostname 127.0.0.1:1080 "$trace_url")" || exit 1
grep -qE '^warp=(plus|on)$' <<< "$trace_output" || exit 1
exit 0
```

Note: the entrypoint's egress watchdog (`EGRESS_FAIL_THRESHOLD`) runs this same script, so keep the mount in place. Without it the check fails on every run and keeps restarting the container; alternatively set `EGRESS_FAIL_THRESHOLD=0` to disable the watchdog.

Update the `docker-compose.yml` file:
1. set env `GOST_ARGS` to `-L :1080 -F=127.0.0.1:40000`
2. mount new healthcheck to `/healthcheck/connected-to-warp.sh`:

For example, the default `docker-compose.yml` file will be changed to:

```yaml
services:
  warp:
    image: ghcr.io/threatpatrols/docker-cfwarp:latest
    container_name: warp
    restart: always
    # add removed rule back (https://github.com/opencontainers/runc/pull/3468)
    device_cgroup_rules:
      - 'c 10:200 rwm'
    ports:
      - "1080:1080"
    environment:
      - WARP_SLEEP=2
      - GOST_ARGS=-L :1080 -F=127.0.0.1:40000
      # - WARP_LICENSE_KEY= # optional
    cap_add:
      # Docker already have them, these are for podman users
      - MKNOD
      - AUDIT_WRITE
      # additional required cap for warp, both for podman and docker
      - NET_ADMIN
    sysctls:
      - net.ipv6.conf.all.disable_ipv6=0
      - net.ipv4.conf.all.src_valid_mark=1
    volumes:
      - ./data:/var/lib/cloudflare-warp
      - ./new-healthcheck.sh:/healthcheck/connected-to-warp.sh
```

After updating the `docker-compose.yml` file, run `docker compose down && docker compose up -d` to restart the container.
