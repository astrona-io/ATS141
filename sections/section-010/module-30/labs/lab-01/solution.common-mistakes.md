---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**Writing the port into `compose.yaml`.** The task keeps `"${WEB_PORT}:80"`. The check `env-port` reads `compose.yaml` and fails when the variable is gone. Put the port in `.env`.

**`WEB_PORT` in `db.env`, or the database settings in `.env`.** `.env` only feeds `${...}` in `compose.yaml`; `env_file` only feeds the container. Each value must be in the file that does its job.

**Changing `db.env` after the first start.** The PostgreSQL image reads `POSTGRES_DB` only when it creates a new database. If you started with a wrong value, run `docker compose down -v` in `~/notes-141-0301` and start again.

**`CREATE TABLE` before the database is ready.** At the first start, `psql` can fail with `database "notes" does not exist` for a few seconds. Wait for the ready line in `docker compose logs db` and run the command again.

**`docker compose down` without `-v` for the old project.** The containers and the network go, but the volume `old-141-0301_old-data` stays, and the check `old-removed` fails. Run `docker compose down -v` in `~/old-141-0301`, or remove the volume with `docker volume rm old-141-0301_old-data`.
