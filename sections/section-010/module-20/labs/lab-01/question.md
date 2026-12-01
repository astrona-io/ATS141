# Write A Compose File With Two Services

Docker Engine and the Compose plugin run on this machine. The folder `/home/student/web-141-0201` holds `html/index.html`, and the images `nginx:1.30.8-alpine` and `redis:8.8.4-alpine` are already pulled.

1. Write `/home/student/web-141-0201/compose.yaml` for the Compose project `web-141-0201` with two services: `web` from `nginx:1.30.8-alpine`, which publishes host port `8081` to container port `80`, mounts the folder `./html` read-only on `/usr/share/nginx/html` and depends on `cache`; and `cache` from `redis:8.8.4-alpine`, which mounts the named volume `cache-data` on `/data`.
2. Start the project so that `web` serves the page from `html/index.html` on port `8081`.
3. Make sure the `cache` container runs with the volume.

You are done when `wget -qO- http://127.0.0.1:8081` prints `<h1>Compose lab 141-0201</h1>`.

Use only `docker compose` to create the containers, and do not change `html/index.html`.
