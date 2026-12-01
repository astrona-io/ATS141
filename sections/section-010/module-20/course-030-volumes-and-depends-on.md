# Volumes And depends_on

A real application has more than one service and keeps data that must survive a restart. A web server needs its pages, and a cache or a database needs a place for its files that is not lost with the container. This part adds a second service, a bind mount, a named volume and a start order to the Compose file.

## The full file

The demo project gets a Redis cache next to the web server. Redis is an in-memory key-value database that the image `redis:8.8.4-alpine` runs on port `6379`. In the `demo-141-0201` folder, save this as `compose.yaml`:

```yaml
name: demo-141-0201
services:
  web:
    image: nginx:1.30.8-alpine
    ports:
      - "8080:80"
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

The file has two new keys under the services and one new top-level key, `volumes`. The sections below explain each one.

## Bind mounts and named volumes

The service `volumes` key mounts storage into the container, like `-v`. An entry has the form `SOURCE:TARGET[:MODE]`, and the source decides the type:

- `./html:/usr/share/nginx/html:ro` is a bind mount. A bind mount puts a folder of the host into the container. A source that starts with `./` or `/` is a host path; Compose resolves `./html` from the folder of the Compose file. The mode `ro` makes the mount read-only inside the container.
- `cache-data:/data` is a named volume. A named volume is storage that Docker Engine creates and manages under `/var/lib/docker/volumes`, independent of any container. A source that is a plain name is a named volume, and the name must also appear under the top-level `volumes` key.

Compose prefixes the volume name with the project name, so `cache-data` becomes the volume `demo-141-0201_cache-data`.

## depends_on

The `depends_on` key sets a start order: Compose creates and starts `cache` before `web`, and stops `web` before `cache`. By default it waits only until the `cache` container has started, not until Redis is ready to answer. For a database that needs time, Compose can wait for a health check with the long form `condition: service_healthy`; this module uses the short form.

![Diagram: the services, the network and the volume of the demo project](images/demo-project.svg)

The drawing shows the project: two containers on the network `demo-141-0201_default`, a bind mount for the pages and a named volume for the cache data.

## Start and check it

Start the project:

```sh
docker compose up -d
```

```text
 Network demo-141-0201_default Creating 
 Volume demo-141-0201_cache-data Creating 
 Volume demo-141-0201_cache-data Created 
 Network demo-141-0201_default Created 
 Container demo-141-0201-cache-1 Creating 
 Container demo-141-0201-cache-1 Created 
 Container demo-141-0201-web-1 Creating 
 Container demo-141-0201-web-1 Created 
 Container demo-141-0201-cache-1 Starting 
 Container demo-141-0201-cache-1 Started 
 Container demo-141-0201-web-1 Starting 
 Container demo-141-0201-web-1 Started 
```

Compose created the network and the volume first, then started `cache` before `web`, as `depends_on` asks. Then check the result. The web server now serves the page from the bind mount, and it reaches the cache by its service name:

```sh
wget -qO- http://127.0.0.1:8080
docker compose exec web ping -c 1 cache
```

```text
<h1>Compose demo</h1>
PING cache (172.18.0.2): 56 data bytes
64 bytes from 172.18.0.2: seq=0 ttl=64 time=0.082 ms

--- cache ping statistics ---
1 packets transmitted, 1 packets received, 0% packet loss
round-trip min/avg/max = 0.082/0.082/0.082 ms
```

The mount is read-only, so the container cannot change the pages:

```sh
docker compose exec web touch /usr/share/nginx/html/x
```

```text
touch: /usr/share/nginx/html/x: Read-only file system
```

## Data in the named volume survives

Write a key to Redis and ask it to save its data to `/data`:

```sh
docker compose exec cache redis-cli SET visits 1
docker compose exec cache redis-cli SAVE
```

```text
OK
OK
```

`docker compose down` removes the containers and the network, but it keeps named volumes. Start the project again and read the key:

```sh
docker compose down
docker compose up -d
docker compose exec cache redis-cli GET visits
docker volume ls --filter name=demo-141-0201
```

```text
1
DRIVER    VOLUME NAME
local     demo-141-0201_cache-data
```

This output leaves out the `down` and `up` progress lines. The new `cache` container found the key, because it mounted the same volume. To remove the volume too, add `-v`:

```sh
docker compose down -v
```

```text
 Container demo-141-0201-web-1 Stopping 
 Container demo-141-0201-web-1 Stopped 
 Container demo-141-0201-web-1 Removing 
 Container demo-141-0201-web-1 Removed 
 Container demo-141-0201-cache-1 Stopping 
 Container demo-141-0201-cache-1 Stopped 
 Container demo-141-0201-cache-1 Removing 
 Container demo-141-0201-cache-1 Removed 
 Network demo-141-0201_default Removing 
 Volume demo-141-0201_cache-data Removing 
 Volume demo-141-0201_cache-data Removed 
 Network demo-141-0201_default Removed 
```

You can now describe a whole application with services, ports, environment variables, storage and a start order in one file. The remaining question is how to run and look after that application day to day.

## Common pitfalls

> [!WARNING]
> - A named volume used by a service must also be listed under the top-level `volumes` key, or `docker compose config` fails with `service "web" refers to undefined volume html: invalid compose project`.
> - `html:/usr/share/nginx/html` without `./` is a named volume called `html`, not your folder; without a top-level `html:` entry Compose rejects it. Start host paths with `./` or `/`.
> - `depends_on` orders the start; it does not wait until the program inside is ready unless you use `condition: service_healthy` with a health check.
