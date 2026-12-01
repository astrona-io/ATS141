# From docker run To A Compose File

A single container is easy to start with `docker run`. An application of several containers is not: each one needs its own long command, and the commands must run in the right order with the same network. Docker Compose solves this by reading the whole application from one file. This part writes a first Compose file for one container and starts it.

## What Docker Compose is

Docker Compose is a Docker CLI plugin that runs `docker compose` commands. It reads a Compose file, a YAML file that describes the containers of an application, and asks Docker Engine to create the networks, volumes and containers that the file describes. YAML is a plain text format that uses indentation to nest keys.

The default file name is `compose.yaml` in the current folder. Compose also finds the older names `compose.yml`, `docker-compose.yaml` and `docker-compose.yml`, but `compose.yaml` is the name to use for new files.

Everything that Compose creates from one file belongs to one Compose project. A project has a name, and Compose puts that name into the names of its containers, networks and volumes. By default the project name is the name of the folder that holds the file.

## One command, one file

Here is a web server as you would start it by hand. It publishes container port `80` on host port `8080` and sets one environment variable. You do not need to run it; the Compose file below starts the same container:

```sh
docker run -d -p 8080:80 -e NGINX_ENTRYPOINT_QUIET_LOGS=1 nginx:1.30.8-alpine
```

The same container as a Compose file looks like this. Go to the folder of the demo project and save this as `compose.yaml`:

```sh
cd ~/demo-141-0201
```

```yaml
name: demo-141-0201
services:
  web:
    image: nginx:1.30.8-alpine
    ports:
      - "8080:80"
    environment:
      NGINX_ENTRYPOINT_QUIET_LOGS: "1"
```

The top-level key `name` sets the project name. The key `services` holds one entry per container type; here it has one service named `web`. Each option of the `docker run` command became a key of the service. The file has no `version:` key: the current Compose file format does not use it, and Compose ignores it with a warning.

## Check the file before you start it

`docker compose config` reads the file, checks it, and prints the full model that Compose will use:

```sh
docker compose config
```

```text
name: demo-141-0201
services:
  web:
    environment:
      NGINX_ENTRYPOINT_QUIET_LOGS: "1"
    image: nginx:1.30.8-alpine
    networks:
      default: null
    ports:
      - mode: ingress
        target: 80
        published: "8080"
        protocol: tcp
networks:
  default:
    name: demo-141-0201_default
```

Compose sorted the keys, wrote the port in its long form, and added a network named `default`. That network does not appear in your file: Compose creates one network for every project and attaches every service to it.

## Start it

Start the project in the background:

```sh
docker compose up -d
```

```text
 Network demo-141-0201_default Creating 
 Network demo-141-0201_default Created 
 Container demo-141-0201-web-1 Creating 
 Container demo-141-0201-web-1 Created 
 Container demo-141-0201-web-1 Starting 
 Container demo-141-0201-web-1 Started 
```

Then check the result. `docker compose ps` lists the containers of the project, and the page answers on port `8080`; the output below is the first four lines of the page:

```sh
docker compose ps
wget -qO- http://127.0.0.1:8080
```

```text
NAME                  IMAGE                 COMMAND                  SERVICE   CREATED                  STATUS                  PORTS
demo-141-0201-web-1   nginx:1.30.8-alpine   "/docker-entrypoint.…"   web       Less than a second ago   Up Less than a second   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
```

![Diagram: how Compose turns compose.yaml into a project](images/compose-file-to-project.svg)

The drawing shows what happened. The Compose plugin read `compose.yaml` and asked Docker Engine for a network named `demo-141-0201_default` and a container named `demo-141-0201-web-1`.

Remove the project again. `docker compose down` stops and removes the containers and the network of the project:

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

You now have a Compose file that does the work of one `docker run` command. The next question is what each key of a service means and which ones you need most.

## Common pitfalls

> [!WARNING]
> - YAML uses spaces for indentation, never tabs. A key at the wrong depth belongs to another parent, and `docker compose config` reports an error or shows the key in the wrong place.
> - Without `name:`, the project name comes from the folder. Two copies of the file in folders with the same name then share one project.
> - Do not add `version:`. It is obsolete, and old examples with `version: "3"` are no reason to keep it.
