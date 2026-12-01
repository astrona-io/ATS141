# Run A Compose Project With Environment Files

Docker Engine and the Compose plugin run on this machine. `/home/student/notes-141-0301/compose.yaml` describes the project `notes-141-0301`: a `web` service that publishes `${WEB_PORT}` and a `db` service from `postgres:18.7-alpine` that reads `env_file: db.env`. Neither `.env` nor `db.env` exists yet. The old project `old-141-0301` in `/home/student/old-141-0301` is still running.

1. Create `/home/student/notes-141-0301/.env` that sets `WEB_PORT=8082`, and start the project so that `web` answers on port `8082`.
2. Create `/home/student/notes-141-0301/db.env` that sets a non-empty `POSTGRES_PASSWORD` and `POSTGRES_DB=notes`, so that the `db` container runs with them.
3. In the database `notes`, create a table named `notes`.
4. Remove the project `old-141-0301` with its containers, network and named volume.

You are done when `wget -qO- http://127.0.0.1:8082` prints the nginx welcome page and `\dt` in the database `notes` lists the table `notes`.

Do not edit `compose.yaml`, and do not start the containers with `docker run`.
