---
title: "Guided Practice: The Compose File"
---
# Guided Practice: The Compose File

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine and the Compose plugin, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

The images `nginx:1.30.8-alpine` and `redis:8.8.4-alpine` are already pulled, and the folder `demo-141-0201/html` holds a small web page. Check it:

```sh
docker image ls
ls -R ~/demo-141-0201
```

## Suggested exercises

1. In `~/demo-141-0201`, write a `compose.yaml` with one `web` service, run `docker compose config`, and compare the output with your file.
2. Start it with `docker compose up -d`, open the page with `wget`, and remove it with `docker compose down`.
3. Add an environment variable and read it with `docker compose exec web printenv`.
4. Add the `cache` service, the bind mount and the named volume, and check that `web` reaches `cache` by name.
5. Remove the top-level `volumes` key and read the error of `docker compose config`.
6. Store a key in Redis, run `docker compose down` and `up -d`, and read the key again. Then remove everything with `docker compose down -v`.
