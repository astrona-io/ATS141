# Connect Two Containers On A User-Defined Network

Docker Engine runs on this machine. The container `api-141-0101` (image `nginx:1.30.8-alpine`) runs on the default bridge network, and the image `busybox:1.37.0` is already pulled.

1. Create a user-defined bridge network named `shop-141-0101`.
2. Connect the running container `api-141-0101` to `shop-141-0101`.
3. Run a container named `client-141-0101` from `busybox:1.37.0` with the command `sleep 3600`, attached to `shop-141-0101`.
4. Make sure `client-141-0101` gets the nginx welcome page from `http://api-141-0101`.

You are done when `docker exec client-141-0101 wget -qO- http://api-141-0101` prints the nginx welcome page.

Do not remove or create `api-141-0101` again, and do not use IP addresses or `--link`.
