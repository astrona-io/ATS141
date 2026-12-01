---
title: Why Each Step Works
order: 1
summary: Why the port goes in .env, the database settings in db.env, and why the old project needs -v.
---

# Why Each Step Works

**`.env` for the port.** `compose.yaml` publishes `"${WEB_PORT}:80"`. Compose reads `.env` in the project folder and replaces `${WEB_PORT}` before it creates the container. Without the file, the variable is empty, Compose warns, and Docker Engine picks a random host port.

**`db.env` for the database.** `env_file: db.env` passes the file's variables into the `db` container. The PostgreSQL image needs `POSTGRES_PASSWORD` to start, and creates the database named in `POSTGRES_DB` at its first start.

**Waiting for the ready line.** At its first start, the PostgreSQL image runs a temporary server that sets up the database, then restarts. `database system is ready to accept connections` after the setup means that `psql` commands will work.

**`docker compose exec db psql`.** `exec` runs `psql` inside the running `db` container, where it connects over a local socket as the user `postgres`. No port has to be published for this.

**`down -v` in the old project's folder.** Compose needs the project's file to know what belongs to it, so the command runs in `~/old-141-0301` (or with `-p old-141-0301`). Plain `down` would keep the volume `old-141-0301_old-data`; `-v` removes it too.
