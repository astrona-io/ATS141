# Summary

`docker compose up -d` creates what a project still needs and starts every service in the background. `docker compose ps` lists the containers of the project in the current folder, with `-a` for stopped ones too, and `docker compose logs` prints their output, per service with `--tail` and `-f` when you need it. `Started` only means the process began; the status and the logs show whether it keeps running.

`docker compose exec <service> <command>` runs a command in the running container of a service, with `-T` in scripts. `stop` and `start` keep the containers; `down` removes the containers and the network and keeps named volumes; `down -v` also removes the named volumes and the data in them. Compose labels everything it creates with `com.docker.compose.project`, so a label filter shows what is left of a project.

Compose replaces `${NAME}` in `compose.yaml` with values from the shell or from `.env` in the project folder; the shell wins, `${NAME:-default}` gives a default, and an unset variable becomes an empty string with a warning. `docker compose config` shows the result, and `up -d` recreates only the services whose model changed. `env_file` is different: it passes the variables of a file into a container, which keeps passwords out of `compose.yaml`.

Key facts to remember:

- `.env` feeds `compose.yaml`; `env_file` feeds the container.
- Run `docker compose` in the project folder, or pass `-p`.
- `down` keeps volumes; `down -v` deletes them.
- Never commit `.env` or `env_file` files that hold secrets.

<!-- astrona:playground:destroy -->
