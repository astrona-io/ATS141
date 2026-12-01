---
title: "Guided Practice: Good Habits For Images And Hosts"
---
# Guided Practice: Good Habits For Images And Hosts

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

The images `python:3.14.10-slim`, `nginx:1.30.8-alpine` and `alpine:3.24.4` are already pulled. Check them and their digests:

```sh
docker image ls
docker image inspect python:3.14.10-slim --format '{{index .RepoDigests 0}}'
```

## Suggested exercises

1. Create `~/beacon-141-0401` with `app.py`, `beacon.env` and the wrong Dockerfile from the module, build it, and find the key with `docker image inspect` and in `/app`.
2. Fix the Dockerfile with `COPY app.py .`, a `useradd` user and `USER`, add a `.dockerignore`, and build again.
3. Run the fixed image with `--env-file` and check `id` in the container.
4. Pin the base image by digest in `FROM` and build once more.
5. Read `docker system df`, remove your containers and images by name, and read it again.
6. Run `docker image prune` and `docker container prune`, read what they ask, and answer as you see fit; in this playground nothing else needs the objects.
