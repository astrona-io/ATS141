# Summary

Docker Compose is a Docker CLI plugin that reads a Compose file, `compose.yaml` by default, and asks Docker Engine to create the networks, volumes and containers it describes. Everything from one file is a Compose project. Its name comes from the top-level `name` key or from the folder, and it prefixes every object: the service `web` of the project `demo-141-0201` runs as the container `demo-141-0201-web-1`. The current file format has no `version:` key.

Each entry under `services` is a service. `image` names the image with a pinned tag. `ports` publishes ports as quoted `"HOST:CONTAINER"` strings, and `environment` sets variables as a map or a list. Compose attaches every service to the project network `<project>_default`, where the containers reach each other by service name on the container port.

The service `volumes` key mounts storage. A source that starts with `./` or `/` is a bind mount of a host folder, and `:ro` makes it read-only. A plain name is a named volume that must also be listed under the top-level `volumes` key and that Docker Engine keeps across `docker compose down`; `docker compose down -v` removes it. `depends_on` starts a service after the services it names, without waiting for them to be ready unless a health check condition is used. `docker compose config` checks the file and prints the full model.

Key facts to remember:

- One service, one container by default, named `<project>-<service>-1`.
- Quote ports, and put the host port first.
- `./folder` is a bind mount; `name` is a named volume.
- `depends_on` orders the start; it is not a readiness check.

<!-- astrona:playground:destroy -->
