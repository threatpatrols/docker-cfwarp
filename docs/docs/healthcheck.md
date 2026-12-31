# Healthcheck & Watchdog

## Docker Healthcheck

The container ships a Docker `HEALTHCHECK` (`--interval=15s --timeout=5s --start-period=10s --retries=3`) that runs `/healthcheck/index.sh`. By default it verifies live WARP egress by querying `WARP_TRACE_URL` (`https://cloudflare.com/cdn-cgi/trace`, with a 4-second `curl --max-time 4` cap) for `warp=on` or `warp=plus`. After 3 consecutive failures, Docker marks the container `unhealthy`.

Inspect health status at any time:

```bash
docker ps --filter name=warp
docker inspect --format '{{json .State.Health}}' warp | jq .
```

## Entrypoint Supervisor & Egress Watchdog

Docker restart policies act on container **exit**, not on health status, so an unhealthy container is not restarted by Docker alone. Recovery comes from the entrypoint supervisor:

- **Process liveness:** Checks that `warp-svc` and `gost` are running at least every 5 seconds; if either dies, the container exits so Docker restarts it.
- **Egress watchdog:** After an initial `EGRESS_GRACE_PERIOD` (default `15`s), runs `/healthcheck/connected-to-warp.sh` every `EGRESS_CHECK_INTERVAL` (default `5`s). After `EGRESS_FAIL_THRESHOLD` consecutive failures (default `8`, ~35–70s), the supervisor exits the container so Docker's restart policy recovers it.
- **Custom trace URL:** Set `WARP_TRACE_URL` (e.g. `https://1.1.1.1/cdn-cgi/trace`) to avoid DNS lookups during checks.

Registration is persisted in `/var/lib/cloudflare-warp`, so restarts reuse the existing registration and reconnect automatically.

!!! warning "Deliberate disconnect & Zero Trust enrollment"
    A deliberate `warp-cli disconnect` is persisted in `./data`. With the watchdog enabled, a disconnected container (or one mid-Zero Trust enrollment) will be restarted repeatedly. Set `EGRESS_FAIL_THRESHOLD=0` during debugging or interactive enrollment.

## Host Connectivity Check

If you experience a [host connectivity issue](host-connectivity.md), setting `BETA_FIX_HOST_CONNECTIVITY=1` adds a host-connectivity check and automatic `nftables`/ip-rule fix inside Docker's 15-second `HEALTHCHECK` (`/healthcheck/index.sh` — not the entrypoint's 5-second egress loop).

**Note:** This beta feature may interfere with access to certain corporate intranet services whose subnets overlap with Docker networks.

To disable automatic container restarts, remove `restart: always` from `docker-compose.yml`. You can also override `healthcheck:` parameters directly in `docker-compose.yml`.
