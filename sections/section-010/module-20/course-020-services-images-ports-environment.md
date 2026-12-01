# Services, Images, Ports And Environment

A Compose file can describe many containers, and each one needs an image, maybe a published port and some settings. These live under the `services` key. This part explains the service keys you use most, and how Compose names the containers it makes from them.

## A service and its containers

A service is one entry under `services`: a name and the settings for the containers of that name. Compose creates one container per service by default. It names the container `<project>-<service>-<number>`, so the service `web` of the project `demo-141-0201` becomes the container `demo-141-0201-web-1`. The number grows when you run more than one copy of a service.

The service name matters for a second reason. Compose attaches every service to the project network and registers the service name in Docker's DNS server. The containers of the project reach each other by service name, such as `http://web` or `cache:6379`, without any extra setting.

## image

The `image` key names the image to run, exactly as in `docker run`. Always give a tag, such as `nginx:1.30.8-alpine`. Without a tag, Docker uses `latest`, and the file can start a different version next month. When the image is not on the host, `docker compose up` pulls it before it creates the container.

A service can have `build:` instead of `image:` and build its image from a Dockerfile. This module keeps to ready-made images.

## ports

The `ports` key publishes container ports on the host, like `-p`. Each entry is `"HOST:CONTAINER"`:

```yaml
    ports:
      - "8080:80"
```

Always quote port entries. YAML reads some unquoted values with a colon as numbers in base 60, so `"22:22"` without quotes is not safe. `docker compose config` shows each entry in its long form with `target` (the container port) and `published` (the host port).

Only publish the ports that must be reached from outside Docker. A database that only the web service uses needs no `ports` entry: the web service reaches it on the project network.

## environment

The `environment` key sets environment variables in the container, like `-e`. You can write it as a map or as a list:

```yaml
    environment:
      NGINX_ENTRYPOINT_QUIET_LOGS: "1"
```

```yaml
    environment:
      - NGINX_ENTRYPOINT_QUIET_LOGS=1
```

Both forms give the container the same variable. In the map form, quote values that YAML could read as something else: `"1"`, `"true"`, `"yes"` and `"on"`. Check the value inside the running container with `docker compose exec`, which runs a command in the container of a service:

```sh
docker compose up -d
docker compose exec web printenv NGINX_ENTRYPOINT_QUIET_LOGS
```

```text
 Network demo-141-0201_default Creating 
 Network demo-141-0201_default Created 
 Container demo-141-0201-web-1 Creating 
 Container demo-141-0201-web-1 Created 
 Container demo-141-0201-web-1 Starting 
 Container demo-141-0201-web-1 Started 
1
```

The container sees the value `1`. Remove the project before you go on:

```sh
docker compose down
```

```text
 Container demo-141-0201-web-1 Stopping 
 Container demo-141-0201-web-1 Stopped 
 Container demo-141-0201-web-1 Removing 
 Container demo-141-0201-web-1 Removed 
 Network demo-141-0201_default Removing 
 Network demo-141-0201_default Removed 
```

## Keys and the matching docker run options

The keys of this part map directly to options you already know:

| Compose key | `docker run` option | Example |
|---|---|---|
| `image` | the image argument | `nginx:1.30.8-alpine` |
| `ports` | `-p` | `"8080:80"` |
| `environment` | `-e` | `NGINX_ENTRYPOINT_QUIET_LOGS: "1"` |
| `name` (top level) | the prefix of `--name` | `demo-141-0201` |

You can now describe one container with an image, a port and settings, and you know how Compose names it. What the file still lacks is storage and a second service that must start first.

## Common pitfalls

> [!WARNING]
> - Write ports as quoted strings: `"8080:80"`, not `8080:80`.
> - The host port comes first. `"80:8080"` publishes host port `80` and sends it to container port `8080`, where nginx does not listen.
> - Containers of the project reach each other by service name on the container port, not on the published host port.
