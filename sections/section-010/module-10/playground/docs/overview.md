---
title: "Guided Practice: Networks And Name Resolution"
---
# Guided Practice: Networks And Name Resolution

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

The images `nginx:1.30.8-alpine`, `busybox:1.37.0` and `alpine:3.24.4` are already pulled, and no container runs. Check it:

```sh
docker image ls
docker network ls
```

## Suggested exercises

1. Run an nginx container on the default bridge and try to reach it by name from a `busybox:1.37.0` container. Read the `bad address` error.
2. Create a user-defined network, start both containers on it, and fetch the page by name with `wget`.
3. Compare the `nameserver` line of `/etc/resolv.conf` in a container on the default bridge and in one on your network.
4. Give a second container a `--network-alias` and reach it by the alias.
5. Connect a running container to your network with `docker network connect`, list its networks with `docker inspect`, then disconnect it and try the name again.
6. Try `docker network rm` while a container is attached, read the error, then remove the containers and the network.
