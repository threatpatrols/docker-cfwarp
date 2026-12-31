# MASQUE Protocol

[MASQUE](https://blog.cloudflare.com/zero-trust-warp-with-a-masque/) is WARP's newer transport protocol, which is less likely to be blocked by corporate or ISP firewalls than WireGuard.

If you are using Zero Trust, go to the Cloudflare Zero Trust portal and set the [device tunnel protocol](https://developers.cloudflare.com/cloudflare-one/connections/connect-devices/warp/configure-warp/warp-settings/#device-tunnel-protocol) to MASQUE.

If you are using a consumer account, you can enable MASQUE by following the steps below:

1. Run `docker exec -it warp bash` to enter the container shell.
2. Run `warp-cli --accept-tos tunnel protocol set MASQUE` to enable MASQUE.
3. Run `warp-cli --accept-tos settings list` to verify that MASQUE is enabled.

## QLog

By default, QLog is disabled in the image due to [a known issue that it will generate a large amount of logs](https://www.reddit.com/r/CloudFlare/comments/1g6h9rt/what_are_qlogs/). If you want to enable QLog, you can pass `DEBUG_ENABLE_QLOG=true` to the container.
