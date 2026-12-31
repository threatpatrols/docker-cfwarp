# docker-cfwarp

Run [Cloudflare WARP](https://1.1.1.1/) in Docker, route docker service traffic via Cloudflare WARP acting as NAT and expose a
SOCKS5/HTTP proxy using [GOST](https://github.com/ginuerzh/gost)

This is a fork of the very awesome [cmj2002/warp-docker](https://github.com/cmj2002/warp-docker) with small improvements and packaged as a smaller image.

## Docker Pull
```shell
docker pull ghcr.io/threatpatrols/docker-cfwarp:latest
```

## Github Container Repo
* https://github.com/threatpatrols/docker-cfwarp/pkgs/container/docker-cfwarp

## Usage

`docker-compose.yml`:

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
      # - WARP_LICENSE_KEY= # optional
      # - WARP_ENABLE_NAT=1 # enable nat
    cap_add:
      # Docker already has these, they are for podman users
      - MKNOD
      - AUDIT_WRITE
      # required by warp for both podman and docker
      - NET_ADMIN
    sysctls:
      - net.ipv6.conf.all.disable_ipv6=0
      - net.ipv4.conf.all.src_valid_mark=1
      # - net.ipv4.ip_forward=1 # required for WARP_ENABLE_NAT=1
      # - net.ipv6.conf.all.forwarding=1 # required for WARP_ENABLE_NAT=1
      # - net.ipv6.conf.all.accept_ra=2 # required for WARP_ENABLE_NAT=1
    volumes:
      - ./data:/var/lib/cloudflare-warp
```

Start it:

```bash
docker compose up -d
```

Check it works (SOCKS5 or HTTP proxy):

```bash
curl --socks5-hostname 127.0.0.1:1080 https://cloudflare.com/cdn-cgi/trace
curl -x http://127.0.0.1:1080 https://cloudflare.com/cdn-cgi/trace
```

If the output contains `warp=on` or `warp=plus`, WARP is connected.

## Configuration

- `WARP_SLEEP` - minimum seconds to wait for the WARP daemon to start before polling its IPC socket (default `2`).
- `GOST_ARGS` - arguments passed to GOST (default `-L :1080`).
- `WARP_LICENSE_KEY` - optional WARP+ license key.
- `WARP_ENABLE_NAT` - set to run as a NAT gateway.
- `BETA_FIX_HOST_CONNECTIVITY` - set to add host-connectivity checks and fixes.
- `REGISTER_WHEN_MDM_EXISTS` - set to register a consumer account even when `mdm.xml` exists.
- `DEBUG_ENABLE_QLOG` - set to enable WARP QLog debugging output (disabled by default to avoid excessive disk usage).
- `EGRESS_FAIL_THRESHOLD` - number of consecutive failed egress checks before the entrypoint supervisor exits the container so the restart policy recovers it (default `8`, roughly 35-70 seconds of consecutive failures at the default 5-second check interval; `0` disables the watchdog). Without this, a dead or wedged `warp-svc` would leave a running but unhealthy container since Docker restart policies act on container exit, not health status.
- `EGRESS_CHECK_INTERVAL` - seconds between supervisor egress checks (default `5`; process liveness for `warp-svc` and `gost` is checked at least every 5 seconds).
- `EGRESS_GRACE_PERIOD` - seconds after starting `gost` before the supervisor begins egress checks (default `15`; `0` disables the startup grace period).
- `WARP_TRACE_URL` - trace endpoint queried by the healthcheck and supervisor egress watchdog (default `https://cloudflare.com/cdn-cgi/trace`, e.g. set `https://1.1.1.1/cdn-cgi/trace` to avoid DNS lookups).

Data is persisted in the `./data` volume. Delete it to re-register, for example after
changing `WARP_LICENSE_KEY`.

## Image tags

Multi-arch images (`linux/amd64`, `linux/arm64`) are published with tags `latest`, `{WARP_VERSION}-{GOST_VERSION}` (e.g. `2026.7.1377.0-2.12.0`), and `{WARP_VERSION}-{GOST_VERSION}-{COMMIT_SHA}`.

## Building

The `Build and publish Docker image` workflow builds and pushes to ghcr.io. To build
locally:

```bash
docker build -t docker-cfwarp .
```

## Testing

Development and build tests live in [tests/](tests/README.md):

```bash
# Fast offline static/unit checks + Docker build & image verification
./tests/run.sh

# Full suite including live WARP container integration tests
./tests/run.sh all
```

## Further reading

- Full documentation: [threatpatrols.github.io/docker-cfwarp](https://threatpatrols.github.io/docker-cfwarp/) (source in [docs/docs/](docs/docs/index.md))
- How it works from the original author Caomingjun: [blog post](https://blog.caomingjun.com/run-cloudflare-warp-in-docker/en/#How-it-works).
