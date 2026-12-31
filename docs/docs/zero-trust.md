# Zero Trust

!!! warning "Disable the egress watchdog during enrollment"
    Deleting the default registration causes `connected-to-warp.sh` to return `warp=off`. With the default egress watchdog enabled (`EGRESS_FAIL_THRESHOLD=8`, `EGRESS_CHECK_INTERVAL=5`), the supervisor will exit and restart the container after ~35 seconds and auto-register a fresh consumer account before you finish browser SSO login.

    Set `EGRESS_FAIL_THRESHOLD=0` in your `docker-compose.yml` (and recreate the container) before starting enrollment, then remove it or restore `EGRESS_FAIL_THRESHOLD=8` once `warp-cli --accept-tos status` reports `Connected`.

If you want to use the WARP client with Cloudflare Zero Trust, start the container without a license key and with `EGRESS_FAIL_THRESHOLD=0`, enter the container with `docker exec -it warp bash`, and follow these steps:

1. `warp-cli --accept-tos registration delete` to delete the current registration
2. `warp-cli --accept-tos registration new <your-team-name>` to enroll the device
3. Open the link in the output in a browser and follow the instructions to complete the registration
4. On the success page, right-click and select **View Page Source**.
5. Find the HTML metadata tag that contains the token. For example, `<meta http-equiv="refresh" content="0;url=com.cloudflare.warp://acmecorp.cloudflareaccess.com/auth?token=yeooilknmasdlfnlnsadfojDSFJndf_kjnasdf..." />`
6. Copy the URL field: `com.cloudflare.warp://<your-team-name>.cloudflareaccess.com/auth?token=<your-token>`
7. In the terminal, run the following command using the URL obtained in the previous step: `warp-cli --accept-tos registration token com.cloudflare.warp://<your-team-name>.cloudflareaccess.com/auth?token=<your-token>`. If you get an API error, the token has expired — refresh the web page and grab the new token from the page source.
8. `warp-cli --accept-tos connect` to reconnect using the new registration.
9. Wait until `warp-cli --accept-tos status` shows `Connected`.
10. Try `curl --socks5-hostname 127.0.0.1:1080 https://cloudflare.com/cdn-cgi/trace` to verify the connection.

This is only needed the first time. After the device is enrolled, the registration information is stored in the `./data` directory. As long as you keep that volume intact, the container will automatically reuse the registration after restart or recreate.
