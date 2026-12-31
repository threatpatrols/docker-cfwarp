# Podman

[Podman](https://podman.io/) has [stricter default security settings than Docker](https://blog.caomingjun.com/linux-capabilities-in-docker-and-podman/en/), so additional capabilities are required for the container to work properly. If your Podman installation is rootful, you can use the default `docker-compose.yml` file, as the additional capabilities (`MKNOD`, `AUDIT_WRITE`, `NET_ADMIN`) are already included.

[Rootless Podman has additional limitations](https://github.com/containers/podman/issues/7866). You can mount `/dev/net/tun` to avoid permission issues. Example command to run the container with Podman:

```bash
podman run -d \
  --name warp \
  --restart always \
  -p 1080:1080 \
  -e WARP_SLEEP=2 \
  --cap-add=NET_ADMIN \
  --device=/dev/net/tun \
  --sysctl net.ipv6.conf.all.disable_ipv6=0 \
  --sysctl net.ipv4.conf.all.src_valid_mark=1 \
  -v ./data:/var/lib/cloudflare-warp \
  ghcr.io/threatpatrols/docker-cfwarp:latest
```

!!! tip "SELinux hosts (Fedora / RHEL)"
    On SELinux-enforcing hosts, append `:Z` to the volume mount (`-v ./data:/var/lib/cloudflare-warp:Z`) so the container can write registration state to `./data`.

!!! note
    This community-contributed Podman example was originally shared by [@tony-sung](https://github.com/cmj2002/warp-docker/issues/30#issuecomment-2371448959).
