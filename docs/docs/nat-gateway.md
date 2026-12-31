# NAT Gateway

Instead of using a SOCKS5 proxy, you can also route your traffic through `docker-cfwarp` with `WARP_ENABLE_NAT=1` and IP forwarding enabled. When `WARP_ENABLE_NAT=1` is set, the container configures both IPv4 and IPv6 `nftables` masquerading and TCP MSS clamping automatically.

![Use docker-cfwarp as a NAT gateway](images/nat-gateway-tldr.svg)

## Steps
- Turn on NAT by setting `WARP_ENABLE_NAT=1`.

    First create an external Docker bridge network with fixed IPv4/IPv6 subnets (enable IPv6 if it is not managed by Docker Compose):

    ```bash
    docker network create --ipv6 \
      --subnet=192.168.255.0/24 \
      --subnet=fd42:4242:2189:ac:255::/80 \
      dockernet
    ```

    Then pin `docker-cfwarp` to fixed IPv4 and IPv6 addresses on that network:
    ```yaml
    # ...
    services:
      warp:
        networks:
          dockernet: # The network docker-cfwarp will use
            ipv4_address: 192.168.255.1 # fixed IPv4
            ipv6_address: fd42:4242:2189:ac:255::1 # fixed IPv6
    # ...
    networks:
      dockernet: # Sample network using external bridged network
        external: true
    ```

    Don't forget to turn IP forwarding on, via sysctl:
    ```yaml
      - net.ipv4.ip_forward=1
      - net.ipv6.conf.all.forwarding=1
      - net.ipv6.conf.all.accept_ra=2
    ```

- Make `docker-cfwarp` the default gateway of the container that you want to browse securely.

    ```bash
    # Log in to your container from host
    docker exec -it <Container Name> /bin/bash

    # Inside your container, run:
    ip route replace default via 192.168.255.1 # fixed IPv4 of docker-cfwarp
    ip -6 route replace default via fd42:4242:2189:ac:255::1 # fixed IPv6 of docker-cfwarp
    ```


- On the **Docker host (as `root` / `sudo`)**, you can use `ip rule` and `iptables` / `nftables` to route other subnets that are not even on the same machine:

    ```bash
    # Run on the Docker host as root (sudo)
    # Create a route table called docker-cfwarp, if not exists
    grep -q "^100 docker-cfwarp$" /etc/iproute2/rt_tables || echo "100 docker-cfwarp" | tee -a /etc/iproute2/rt_tables

    # Add default routes for the docker-cfwarp table
    ip route add 0.0.0.0/0 via 192.168.255.1 table docker-cfwarp
    ip -6 route add ::/0 via fd42:4242:2189:ac:255::1 table docker-cfwarp

    # Create PBR rules to route local LAN traffic to docker-cfwarp
    ip rule add from 192.168.1.0/24 lookup docker-cfwarp
    ip -6 rule add from fd42:4242:2189:cafe::/64 lookup docker-cfwarp
    ```

    The above example routes local subnets `192.168.1.0/24` and `fd42:4242:2189:cafe::/64` using Linux Policy Based Routing (PBR) to `docker-cfwarp`, which performs NAT on the traffic.

    For non-local subnets that are not directly connected, use `iptables` or `nftables` for secondary NAT on the host and apply firewall rules as needed.

## Sample configuration

For example, the default `docker-compose.yml` file can be changed to:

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
      - WARP_ENABLE_NAT=1 # enable nat
    cap_add:
      - MKNOD
      - AUDIT_WRITE
      - NET_ADMIN
    sysctls:
      - net.ipv6.conf.all.disable_ipv6=0
      - net.ipv4.conf.all.src_valid_mark=1
      - net.ipv4.ip_forward=1
      - net.ipv6.conf.all.forwarding=1
      - net.ipv6.conf.all.accept_ra=2
    volumes:
      - ./data:/var/lib/cloudflare-warp
    networks:
      dockernet:
        ipv4_address: 192.168.255.1
        ipv6_address: fd42:4242:2189:ac:255::1

networks:
  dockernet:
    external: true
```

After updating the `docker-compose.yml` file, run `docker compose down && docker compose up -d` to restart the container.
