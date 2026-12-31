# WARP Connector

!!! danger "Out of date"
    **This article is out of date.** Cloudflare has reorganized its Zero Trust documentation and the legacy `mdm.xml` WARP Connector page no longer exists. An archived copy is available on the [Wayback Machine](https://web.archive.org/web/20240128042134/https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/private-net/warp-connector/), **however it may not work as expected due to Cloudflare changes**. Use at your own risk.

    See upstream discussion in [cmj2002/warp-docker#68](https://github.com/cmj2002/warp-docker/issues/68) and current [Cloudflare Zero Trust documentation](https://developers.cloudflare.com/cloudflare-one/).

To attempt a legacy `mdm.xml` WARP Connector setup:

!!! note
    If you have already started the container, stop it and delete the `./data` directory before continuing.

1. Create `mdm.xml` following Cloudflare's WARP Connector / MDM configuration documentation (or the archived guide linked above)
2. Mount `mdm.xml` to `/var/lib/cloudflare-warp/mdm.xml`
3. Start the container

Sample Docker Compose file:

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
    cap_add:
      - MKNOD
      - AUDIT_WRITE
      - NET_ADMIN
    sysctls:
      - net.ipv6.conf.all.disable_ipv6=0
      - net.ipv4.conf.all.src_valid_mark=1
      - net.ipv4.ip_forward=1
    volumes:
      - ./data:/var/lib/cloudflare-warp
      - ./config/warp/mdm.xml:/var/lib/cloudflare-warp/mdm.xml
```
