# Work Inside And Remove A Project

A running application often needs a quick command inside a service: create a table, read a setting, check a file. When the work is done, the project must be stopped or removed without leaving data behind by mistake. This part uses `docker compose exec` on the running database and then compares `stop`, `down` and `down -v`.

## docker compose exec

`docker compose exec` runs a command in the running container of a service. You name the service, not the container. Ask PostgreSQL which database you are connected to, with its client `psql`:

```sh
docker compose exec db psql -U postgres -d board -c "SELECT current_database();"
```

```text
 current_database 
------------------
 board
(1 row)
```

The database `board` exists because the PostgreSQL image created it at the first start from the variable `POSTGRES_DB`. The same command form reads any value inside the container:

```sh
docker compose exec db printenv POSTGRES_DB
```

```text
board
```

`docker compose exec` gives the command a terminal by default, which works when you type it in a shell. In a script with no terminal, add `-T` to switch that off. For an interactive shell, run `docker compose exec db sh`.

## stop and start

`docker compose stop` stops the containers and keeps them. `docker compose start` starts the same containers again:

```sh
docker compose stop
docker compose start
```

```text
 Container board-141-0301-web-1 Stopping 
 Container board-141-0301-web-1 Stopped 
 Container board-141-0301-db-1 Stopping 
 Container board-141-0301-db-1 Stopped 
 Container board-141-0301-db-1 Starting 
 Container board-141-0301-db-1 Started 
 Container board-141-0301-web-1 Starting 
 Container board-141-0301-web-1 Started 
```

Compose stopped `web` before `db` and started them in the opposite order, as `depends_on` asks. Nothing was removed.

## down and down -v

`docker compose down` stops and removes the containers and the networks of the project:

```sh
docker compose down
```

```text
 Container board-141-0301-web-1 Stopping 
 Container board-141-0301-web-1 Stopped 
 Container board-141-0301-web-1 Removing 
 Container board-141-0301-web-1 Removed 
 Container board-141-0301-db-1 Stopping 
 Container board-141-0301-db-1 Stopped 
 Container board-141-0301-db-1 Removing 
 Container board-141-0301-db-1 Removed 
 Network board-141-0301_default Removing 
 Network board-141-0301_default Removed 
```

It does not remove named volumes. Compose puts the label `com.docker.compose.project` on everything it creates, so a label filter finds what is left of the project:

```sh
docker volume ls --filter label=com.docker.compose.project=board-141-0301
```

```text
DRIVER    VOLUME NAME
local     board-141-0301_db-data
```

The database files are still there, and a new `up` would use them again. To remove the project completely, add `-v`, which also removes the named volumes of the project:

```sh
docker compose down -v
docker volume ls --filter label=com.docker.compose.project=board-141-0301
```

```text
 Volume board-141-0301_db-data Removing 
 Volume board-141-0301_db-data Removed 
DRIVER    VOLUME NAME
```

The containers and the network were already gone, so this `down -v` only removed the volume. Run on a running project, it removes everything in one step.

The project is gone, data and all. You can now work inside a project and remove it to the level you need. What is still missing is a clean way to change settings such as the port and the password without editing `compose.yaml`.

## Common pitfalls

> [!WARNING]
> - `docker compose down -v` deletes the data in the named volumes for good. Use plain `down` when you want to keep the data.
> - `docker compose exec` needs a running container. For a stopped project, start it first, or use `docker compose run --rm <service> <command>` for a one-off container.
> - A project started in another folder, or with another `-p`, is a different project. `down` in the wrong folder does not touch it.
