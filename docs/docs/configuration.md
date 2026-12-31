# Configuration

`docker-cfwarp` is configured via environment variables, a persistent data volume, and container capabilities/sysctls.

## Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `WARP_SLEEP` | `2` | Minimum seconds to wait for `warp-svc` to start before polling its IPC socket. |
| `GOST_ARGS` | `-L :1080` | Arguments passed to the [GOST](https://github.com/ginuerzh/gost) proxy listener. |
| `WARP_LICENSE_KEY` | *(empty)* | Optional WARP+ license key registered on first boot. |
| `WARP_ENABLE_NAT` | *(empty)* | Set to any non-empty value (e.g. `1`) to switch WARP to `warp` mode and configure nftables NAT masquerading. |
| `BETA_FIX_HOST_CONNECTIVITY` | *(empty)* | Set to any non-empty value (e.g. `1`) to add host-connectivity checks and automatic nftables/ip-rule fixes to the Docker healthcheck (see [Host Connectivity](host-connectivity.md)). |
| `REGISTER_WHEN_MDM_EXISTS` | *(empty)* | Set to any non-empty value to register a consumer account even when `/var/lib/cloudflare-warp/mdm.xml` exists. |
| `DEBUG_ENABLE_QLOG` | *(empty)* | Set to any non-empty value (e.g. `true`) to enable WARP QLog debugging output. Disabled by default to prevent excessive disk usage. |
| `EGRESS_FAIL_THRESHOLD` | `8` | Consecutive failed egress checks before the entrypoint supervisor exits the container so Docker's restart policy recovers it (~35–70s at the default 5s interval). Set to `0` to disable the watchdog. |
| `EGRESS_CHECK_INTERVAL` | `5` | Seconds between supervisor egress checks (process liveness for `warp-svc` and `gost` is checked at least every 5s). |
| `EGRESS_GRACE_PERIOD` | `15` | Seconds after starting `gost` before the supervisor begins egress checks (`0` disables the startup grace period). |
| `WARP_TRACE_URL` | `https://cloudflare.com/cdn-cgi/trace` | Trace endpoint queried by the healthcheck and supervisor egress watchdog (e.g. set `https://1.1.1.1/cdn-cgi/trace` to avoid DNS lookups). |

## `GOST_ARGS` Examples

By default `GOST_ARGS=-L :1080` serves both SOCKS5 and HTTP proxy traffic on port `1080`. Common overrides:

```yaml
# Require Basic authentication on the proxy
- GOST_ARGS=-L user:pass@:1080

# Listen on a custom port
- GOST_ARGS=-L :10808

# Separate SOCKS5 and HTTP listeners (expose both ports in compose)
- GOST_ARGS=-L socks5://:1080 -L http://:8080
```

## Persistence

WARP registration and device state are persisted in `/var/lib/cloudflare-warp` (mounted from `./data` in the default `docker-compose.yml`). Delete the data directory to force a fresh registration — for example after changing `WARP_LICENSE_KEY`.

## Image Tags & Architectures

Multi-arch images (`linux/amd64`, `linux/arm64`) are published on GHCR (`ghcr.io/threatpatrols/docker-cfwarp`) with three tag formats:

- `latest` — most recent `main` build
- `{WARP_VERSION}-{GOST_VERSION}` — e.g. `2026.7.1377.0-2.12.0`
- `{WARP_VERSION}-{GOST_VERSION}-{COMMIT_SHA}` — immutable commit-pinned build

## Building & Testing Locally

`Dockerfile` accepts optional build arguments: `BASE_IMAGE`, `WARP_VERSION`, `GOST_VERSION`, and `COMMIT_SHA`.

```bash
# Build the container image locally
docker build -t docker-cfwarp .

# Run fast offline static/unit/regression tests and docs build
make check

# Preview documentation locally
make docs-serve

# Run static tests + Docker image build verification
./tests/run.sh

# Run full suite including live WARP container integration tests
./tests/run.sh all
```
