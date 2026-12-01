# Summary

A base image should be an official image, or one from a publisher you trust, pinned to an exact version tag such as `python:3.14.10-slim`. `FROM python` means `python:latest`, which moves with every release. A digest, `@sha256:…`, names one image content and never moves; `docker image inspect --format '{{index .RepoDigests 0}}'` prints it.

Everything that goes into an image stays readable: `ENV` values show in `docker image inspect`, and files from `COPY` stay in their layer even when a later step deletes them. Secrets therefore go in at run time with `--env-file` or `-e`, `COPY` names only the files the application needs, and `.dockerignore` keeps secret files out of the build context. A build step that needs a secret uses `RUN --mount=type=secret`. `useradd` creates a user, and `USER` makes the container's process run as that user instead of root; `docker run --user` can still override it.

`docker system df` shows how much disk space images, containers, volumes and build cache use and how much is reclaimable. The `prune` commands remove unused objects per type, and `docker system prune` combines them; `-a` adds all unused images and `--volumes` adds anonymous volumes. Every prune asks first unless `-f` is given.

Key facts to remember:

- Pin the full version tag of an official base image.
- No secret in `ENV`, `ARG` or a copied file.
- Create a user and set `USER` before `CMD`.
- Read the prune question before you answer `y`; pruned volumes are gone.

<!-- astrona:playground:destroy -->
