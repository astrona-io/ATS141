# Write A Compose File With Two Services — Solution

You solve this lab with one file and one command: write `compose.yaml`, then start it with `docker compose up -d`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Go to the project folder and list it:

```sh
cd ~/web-141-0201
find . -type f
```

```text
./html/index.html
```

The folder has the page but no Compose file yet.

## Step 2: write the Compose file (check `compose-file`)

Save this as `compose.yaml` in `~/web-141-0201`:

```yaml
name: web-141-0201
services:
  web:
    image: nginx:1.30.8-alpine
    ports:
      - "8081:80"
    volumes:
      - ./html:/usr/share/nginx/html:ro
    depends_on:
      - cache
  cache:
    image: redis:8.8.4-alpine
    volumes:
      - cache-data:/data
volumes:
  cache-data:
```

Then check that Compose reads it and finds both services:

```sh
docker compose config --services
```

```text
cache
web
```

## Step 3: start the project (checks `web-serves` and `cache-volume`)

Start it:

```sh
docker compose up -d
```

```text
 Network web-141-0201_default Creating 
 Volume web-141-0201_cache-data Creating 
 Volume web-141-0201_cache-data Created 
 Network web-141-0201_default Created 
 Container web-141-0201-cache-1 Creating 
 Container web-141-0201-cache-1 Created 
 Container web-141-0201-web-1 Creating 
 Container web-141-0201-web-1 Created 
 Container web-141-0201-cache-1 Starting 
 Container web-141-0201-cache-1 Started 
 Container web-141-0201-web-1 Starting 
 Container web-141-0201-web-1 Started 
```

Then check the result:

```sh
docker compose ps
wget -qO- http://127.0.0.1:8081
docker volume ls --filter name=web-141-0201
```

```text
NAME                   IMAGE                 COMMAND                  SERVICE   CREATED         STATUS         PORTS
web-141-0201-cache-1   redis:8.8.4-alpine    "docker-entrypoint.s…"   cache     2 seconds ago   Up 2 seconds   6379/tcp
web-141-0201-web-1     nginx:1.30.8-alpine   "/docker-entrypoint.…"   web       2 seconds ago   Up 2 seconds   0.0.0.0:8081->80/tcp, [::]:8081->80/tcp
<h1>Compose lab 141-0201</h1>
DRIVER    VOLUME NAME
local     web-141-0201_cache-data
```

Both containers run, the page comes from the bind mount, and Compose created the volume `web-141-0201_cache-data`.

## Step 4: submit

Watch the checks until every one is green:

```sh
astrona submit --watch
```

Then grade the lab for real. This ends the attempt:

```sh
astrona submit
```
