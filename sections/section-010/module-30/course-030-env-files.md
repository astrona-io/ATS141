# Environment Files: .env And env_file

The same application runs on a laptop, a test server and a production server, with a different port or password on each. If those values are written into `compose.yaml`, every machine needs its own copy of the file, and passwords end up in version control. Environment files solve this. This part shows the two kinds, which look alike but do different jobs: `.env` sets values for Compose itself, and `env_file` sets values inside a container.

## Interpolation and the .env file

Interpolation means that Compose replaces `${NAME}` in `compose.yaml` with the value of the variable `NAME` before it does anything else. The example project has this port entry:

```yaml
    ports:
      - "${WEB_PORT:-8080}:80"
```

`${WEB_PORT:-8080}` means: the value of `WEB_PORT`, or `8080` when it is unset or empty. Compose looks for the variable in the shell where you run `docker compose`, and in a file named `.env` in the project folder. Start the project in `~/board-141-0301` without a `.env` file:

```sh
docker compose up -d
```

```text
 Volume board-141-0301_db-data Creating 
 Network board-141-0301_default Creating 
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

Without any `WEB_PORT`, the web server got the default port `8080`. Now save this as `.env` in the same folder:

```text
WEB_PORT=8085
```

Then check what Compose makes of the file. `docker compose config` prints the model after interpolation:

```sh
docker compose config | grep -A4 "ports:"
```

```text
    ports:
      - mode: ingress
        target: 80
        published: "8085"
        protocol: tcp
```

The running container still uses `8080`. Run `up -d` again: Compose compares the model with the running containers and recreates only the ones that changed:

```sh
docker compose up -d
docker compose ps --format "table {{.Service}}\t{{.Ports}}"
```

```text
 Container board-141-0301-db-1 Running 
 Container board-141-0301-web-1 Recreate 
 Container board-141-0301-web-1 Recreated 
 Container board-141-0301-web-1 Starting 
 Container board-141-0301-web-1 Started 
SERVICE   PORTS
db        5432/tcp
web       0.0.0.0:8085->80/tcp, [::]:8085->80/tcp
```

`db` kept running; only `web` was recreated with the new port. A variable set in the shell wins over the same variable in `.env`:

```sh
WEB_PORT=8086 docker compose config | grep published
```

```text
        published: "8086"
```

When a variable has no default and is set nowhere, Compose warns and uses an empty string. With `"${WEB_PORT}:80"` and no `WEB_PORT`, the first line of `docker compose config` is:

```text
time="2026-12-01T11:58:36Z" level=warning msg="The \"WEB_PORT\" variable is not set. Defaulting to a blank string."
```

The port entry then has no `published` value, and Docker Engine picks a random host port. Read this warning as an error.

## env_file: variables for the container

The `.env` file only feeds interpolation; its variables do not reach the containers. To set environment variables inside a container from a file, the service uses `env_file`:

```yaml
  db:
    image: postgres:18.7-alpine
    env_file: db.env
```

Compose reads `db.env` line by line, `NAME=value`, and passes every variable to the `db` container, like `--env-file` of `docker run`. Check them inside the container:

```sh
docker compose exec db printenv POSTGRES_PASSWORD POSTGRES_DB
```

```text
board-secret
board
```

The password now lives in `db.env`, not in `compose.yaml`. You can keep `compose.yaml` in version control and keep `db.env` out of it, with a different `db.env` on each machine. When a service has both `env_file` and `environment`, a variable in `environment` wins.

![Diagram: where .env and env_file values go](images/env-files.svg)

The drawing shows the two paths: `.env` and the shell feed `${...}` in `compose.yaml`, and `env_file` feeds the container's environment.

Remove the project and its volume:

```sh
docker compose down -v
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
 Volume board-141-0301_db-data Removing 
 Network board-141-0301_default Removing 
 Volume board-141-0301_db-data Removed 
 Network board-141-0301_default Removed 
```

You now know both kinds of environment file and the command that shows what Compose made of them. Together with `up`, `ps`, `logs`, `exec` and `down -v`, that is the full daily life cycle of a Compose project.

## Common pitfalls

> [!WARNING]
> - Variables in `.env` are for `${...}` in `compose.yaml`; they are not set in the containers. Use `env_file` or `environment` for the container.
> - The `.env` file must be in the project folder and be named exactly `.env`. A file named `env` or `.env.txt` is ignored.
> - A `.env` or `env_file` file with passwords does not belong in version control. Give it file mode `600` so only its owner can read it.
> - The PostgreSQL image reads `POSTGRES_DB` and `POSTGRES_PASSWORD` only when it creates a new database. With an existing volume, changing them does nothing; remove the volume with `down -v` first.
