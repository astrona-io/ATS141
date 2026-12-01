# Run A Compose Project With Environment Files — Solution

You solve this lab with two small files, `docker compose up -d`, one `docker compose exec` and one `docker compose down -v`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List the files of the project and the containers of the old project:

```sh
cd ~/notes-141-0301
ls -A
docker ps --filter label=com.docker.compose.project=old-141-0301 --format '{{.Names}}'
```

```text
compose.yaml
old-141-0301-cache-1
```

The project folder has only `compose.yaml`, and the old project still runs one container.

## Step 2: write the two environment files (checks `env-port` and `db-env`)

Save this as `.env` in `~/notes-141-0301`:

```text
WEB_PORT=8082
```

Save this as `db.env` next to it, and choose your own password:

```text
POSTGRES_PASSWORD=notes-secret-141
POSTGRES_DB=notes
```

Keep the password file private, then check that Compose takes the port from `.env`:

```sh
chmod 600 db.env
docker compose config | grep published
```

```text
        published: "8082"
```

## Step 3: start the project (checks `env-port` and `db-env`)

Start it:

```sh
docker compose up -d
```

```text
 Network notes-141-0301_default Creating 
 Volume notes-141-0301_db-data Creating 
 Volume notes-141-0301_db-data Created 
 Network notes-141-0301_default Created 
 Container notes-141-0301-db-1 Creating 
 Container notes-141-0301-db-1 Created 
 Container notes-141-0301-web-1 Creating 
 Container notes-141-0301-web-1 Created 
 Container notes-141-0301-db-1 Starting 
 Container notes-141-0301-db-1 Started 
 Container notes-141-0301-web-1 Starting 
 Container notes-141-0301-web-1 Started 
```

Then check the result. Wait until the last log line of `db` says that the database is ready; at the first start this takes a few seconds:

```sh
docker compose ps --format "table {{.Service}}\t{{.Status}}\t{{.Ports}}"
docker compose logs db --tail 1
docker compose exec db printenv POSTGRES_DB
```

```text
SERVICE   STATUS         PORTS
db        Up 6 seconds   5432/tcp
web       Up 6 seconds   0.0.0.0:8082->80/tcp, [::]:8082->80/tcp
db-1  | 2026-12-01 11:57:37.329 UTC [1] LOG:  database system is ready to accept connections
notes
```

The page answers on port `8082`; this is the first four lines:

```sh
wget -qO- http://127.0.0.1:8082
```

```text
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
```

## Step 4: create the table (check `table-created`)

```sh
docker compose exec db psql -U postgres -d notes -c "CREATE TABLE notes (id serial PRIMARY KEY, body text);"
docker compose exec db psql -U postgres -d notes -c "\dt"
```

```text
CREATE TABLE
          List of tables
 Schema | Name  | Type  |  Owner   
--------+-------+-------+----------
 public | notes | table | postgres
(1 row)

```

## Step 5: remove the old project (check `old-removed`)

Run `down -v` from the old project's folder, so that Compose finds its file and also removes its named volume:

```sh
cd ~/old-141-0301
docker compose down -v
```

```text
 Container old-141-0301-cache-1 Stopping 
 Container old-141-0301-cache-1 Stopped 
 Container old-141-0301-cache-1 Removing 
 Container old-141-0301-cache-1 Removed 
 Volume old-141-0301_old-data Removing 
 Network old-141-0301_default Removing 
 Volume old-141-0301_old-data Removed 
 Network old-141-0301_default Removed 
```

Then check that nothing with the old project's label is left:

```sh
docker ps -a --filter label=com.docker.compose.project=old-141-0301
docker volume ls --filter label=com.docker.compose.project=old-141-0301
```

```text
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
DRIVER    VOLUME NAME
```

## Step 6: submit

Watch the checks until every one is green:

```sh
astrona submit --watch
```

Then grade the lab for real. This ends the attempt:

```sh
astrona submit
```
