---
title: "Guided Practice: Run An App With Docker Compose"
---
# Guided Practice: Run An App With Docker Compose

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine and the Compose plugin, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

The images `nginx:1.30.8-alpine`, `postgres:18.7-alpine` and `redis:8.8.4-alpine` are already pulled, and no project runs. Check it:

```sh
docker image ls
docker compose ls
```

## Suggested exercises

1. Create the folder `~/board-141-0301` with `compose.yaml` and `db.env` from the module, and start it with `docker compose up -d`.
2. Read the state with `docker compose ps` and the logs with `docker compose logs db --tail 5`, then follow them with `-f`.
3. Run `psql` in the `db` service with `docker compose exec` and create a table.
4. Add a `.env` file with another `WEB_PORT`, compare `docker compose config` before and after, and run `up -d` again to see which container is recreated.
5. Run `docker compose down`, list the volumes with the project label, then start again and check that your table is still there.
6. Remove everything with `docker compose down -v`.
