# Connect Two Containers On A User-Defined Network — Solution

You solve this lab with three `docker` commands: one creates the network, one connects the running web server, and one starts the client on the network. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Check the running container and its network, and that the network does not exist yet:

```sh
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Networks}}' --filter name=api-141-0101
docker network ls --filter name=shop-141-0101
```

```text
NAMES          IMAGE                 NETWORKS
api-141-0101   nginx:1.30.8-alpine   bridge
NETWORK ID   NAME      DRIVER    SCOPE
```

`api-141-0101` is only on the default `bridge` network, where other containers cannot reach it by name.

## Step 2: create the network (check `network-created`)

```sh
docker network create shop-141-0101
```

```text
07fb9dbc1c44e772a7a751b6e3488899cc5a67f92b0194269233f1a33de1af68
```

Docker Engine prints the ID of the new network. Without `--driver`, the network uses the `bridge` driver.

## Step 3: connect the running web server (check `api-connected`)

```sh
docker network connect shop-141-0101 api-141-0101
docker inspect api-141-0101 --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}'
```

```text
bridge shop-141-0101 
```

The first command prints nothing. The second shows that the same container is now on both networks.

## Step 4: start the client on the network (check `client-on-network`)

```sh
docker run -d --name client-141-0101 --network shop-141-0101 busybox:1.37.0 sleep 3600
```

```text
80e724f193622b2804ea449eee13a2829a2bf7df7e00c020782df5f7067ff7a5
```

## Step 5: reach the web server by name (check `name-resolves`)

Run `wget` in the client; the output below is the first four lines of the page:

```sh
docker exec client-141-0101 wget -qO- http://api-141-0101
```

```text
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
```

Docker's DNS server on `shop-141-0101` resolved `api-141-0101` to the web server's address on that network. List the containers on the network as a last check:

```sh
docker network inspect shop-141-0101 --format '{{range .Containers}}{{.Name}} {{end}}'
```

```text
client-141-0101 api-141-0101 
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
