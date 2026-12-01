# Start And Watch A Project

Once a Compose file exists, you need to start the application and know whether it works. A container that starts and exits a second later looks fine in the output of `up`. This part starts a small project and shows the two commands that tell you what really happens: `docker compose ps` and `docker compose logs`.

## The example project

The example has two services: `web` runs nginx, and `db` runs PostgreSQL, an open-source relational database, from the image `postgres:18.7-alpine`. The PostgreSQL image needs at least the variable `POSTGRES_PASSWORD` to start. Create a folder for the project:

```sh
mkdir ~/board-141-0301 && cd ~/board-141-0301
```

Save this as `compose.yaml`:

```yaml
name: board-141-0301
services:
  web:
    image: nginx:1.30.8-alpine
    ports:
      - "${WEB_PORT:-8080}:80"
    depends_on:
      - db
  db:
    image: postgres:18.7-alpine
    env_file: db.env
    volumes:
      - db-data:/var/lib/postgresql
volumes:
  db-data:
```

Save this as `db.env` next to it:

```text
POSTGRES_PASSWORD=board-secret
POSTGRES_DB=board
```

Two lines are new. `${WEB_PORT:-8080}` takes the host port from the variable `WEB_PORT`, or `8080` when it is not set. `env_file: db.env` passes the variables in `db.env` to the `db` container. Both are explained with environment files later in this module; for now they give you a port and a database password.

## docker compose up -d

`docker compose up` creates whatever the project still needs and starts all services. Without `-d`, it stays in the foreground and prints the logs of every container until you press Ctrl+C, which stops the containers. With `-d` (detached), it starts them in the background and gives you the prompt back:

```sh
docker compose up -d
```

```text
 Network board-141-0301_default Creating 
 Volume board-141-0301_db-data Creating 
 Volume board-141-0301_db-data Created 
 Network board-141-0301_default Created 
 Container board-141-0301-db-1 Creating 
 Container board-141-0301-db-1 Created 
 Container board-141-0301-web-1 Creating 
 Container board-141-0301-web-1 Created 
 Container board-141-0301-db-1 Starting 
 Container board-141-0301-db-1 Started 
 Container board-141-0301-web-1 Starting 
 Container board-141-0301-web-1 Started 
```

`Started` only means that Docker Engine started the process. Whether the program inside keeps running is the next question.

## docker compose ps

`docker compose ps` lists the containers of the project in the current folder. A few seconds after the start it shows:

```sh
docker compose ps
```

```text
NAME                   IMAGE                  COMMAND                  SERVICE   CREATED         STATUS         PORTS
board-141-0301-db-1    postgres:18.7-alpine   "docker-entrypoint.s…"   db        5 seconds ago   Up 5 seconds   5432/tcp
board-141-0301-web-1   nginx:1.30.8-alpine    "/docker-entrypoint.…"   web       5 seconds ago   Up 5 seconds   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

Both containers are `Up`. The `PORTS` column shows that only `web` publishes a port; `db` listens on `5432` inside the project network only. By default `ps` lists running containers; `docker compose ps -a` also lists stopped ones. When a container keeps exiting, `ps -a` shows it as `Exited` with its exit code, and the logs tell you why.

## docker compose logs

`docker compose logs` prints what the containers wrote to their standard output and standard error. Docker Engine stores this output for each container. Name a service to see only its lines, and use `--tail` to see only the last lines:

```sh
docker compose logs db --tail 2
```

```text
db-1  | 2026-12-01 11:50:12.998 UTC [67] LOG:  database system was shut down at 2026-12-01 11:50:12 UTC
db-1  | 2026-12-01 11:50:13.001 UTC [1] LOG:  database system is ready to accept connections
```

Each line starts with the service name and the container number. `database system is ready to accept connections` is the line to wait for: the database is up. Without a service name, Compose mixes the lines of all services:

```sh
docker compose logs --tail 1
```

```text
web-1  | 2026/12/01 11:50:12 [notice] 1#1: start worker process 35
db-1   | 2026-12-01 11:50:13.001 UTC [1] LOG:  database system is ready to accept connections
```

`docker compose logs -f` follows the output as it arrives, like `tail -f`; press Ctrl+C to stop following. The containers keep running.

![Diagram: the life cycle of a Compose project](images/compose-life-cycle.svg)

The drawing shows the commands of this module and what each one does to the containers, the network and the volume. The project stays running for the next part.

You can now start a project and see whether its containers run and what they print. The open question is how to work inside a running service and how to take the project down again.

## Common pitfalls

> [!WARNING]
> - `docker compose` commands act on the project of the current folder. Run them from the folder that holds `compose.yaml`, or pass `-p <project>`.
> - `Started` in the output of `up` is not proof that the program works. Check `docker compose ps` and the logs.
> - `docker compose up` without `-d` stops the containers when you press Ctrl+C.
