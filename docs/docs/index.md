# docker-cfwarp

Run [Cloudflare WARP](https://1.1.1.1/) in Docker, route container traffic via Cloudflare WARP acting as a NAT gateway, and expose a SOCKS5/HTTP proxy using [GOST](https://github.com/ginuerzh/gost).

## Quick Start

Pull from GHCR:

```shell
docker pull ghcr.io/threatpatrols/docker-cfwarp:latest
```

Example `docker-compose.yml`:

```yaml
services:
  warp:
    image: ghcr.io/threatpatrols/docker-cfwarp:latest
    container_name: warp
    restart: always
    device_cgroup_rules:
      - 'c 10:200 rwm'
    ports:
      - "1080:1080"
    environment:
      - WARP_SLEEP=2
    cap_add:
      - MKNOD
      - AUDIT_WRITE
      - NET_ADMIN
    sysctls:
      - net.ipv6.conf.all.disable_ipv6=0
      - net.ipv4.conf.all.src_valid_mark=1
    volumes:
      - ./data:/var/lib/cloudflare-warp
```

Start the container:

```bash
docker compose up -d
```

Verify connectivity via SOCKS5 or HTTP proxy (look for `warp=on` or `warp=plus` in the output):

```bash
# SOCKS5 proxy
curl --socks5-hostname 127.0.0.1:1080 https://cloudflare.com/cdn-cgi/trace

# HTTP proxy
curl -x http://127.0.0.1:1080 https://cloudflare.com/cdn-cgi/trace
```

## Guides

- [Configuration](configuration.md) — Environment variables, persistence, image tags, and local testing.
- [Proxy Mode](proxy-mode.md) — Use the container in WARP's proxy mode.
- [NAT Gateway](nat-gateway.md) — Route traffic through the container as a NAT gateway instead of SOCKS5.
- [MASQUE Protocol](masque.md) — Enable MASQUE, WARP's newer transport protocol.
- [Zero Trust](zero-trust.md) — Connect the WARP client with Cloudflare Zero Trust.
- [WARP Connector](warp-connector.md) — Configure a Cloudflare WARP Connector container.
- [Podman](podman.md) — Run `docker-cfwarp` under Podman.
- [Healthcheck & Watchdog](healthcheck.md) — Container health checks and supervisor egress watchdog.
- [Host Connectivity](host-connectivity.md) — Resolve host connectivity issues under Zero Trust.
- [TUN Not Permitted](tun-not-permitted.md) — Resolve `Operation not permitted` when opening `/dev/net/tun`.
- [License](license.md) — GPL-3.0 license and upstream attribution.

---

Maintained by Threat Patrols Pty Ltd at [github.com/threatpatrols/docker-cfwarp](https://github.com/threatpatrols/docker-cfwarp).
