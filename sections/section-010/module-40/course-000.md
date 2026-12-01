# Good Habits For Images And Hosts

An image that works is not yet an image you can trust. It may change under you at the next build, carry a password in one of its layers, or run its process as root. A Docker host that runs for months fills its disk with old images, stopped containers and build cache. This module covers the habits that prevent these problems: pinned official base images, no secrets in images, a non-root user, and regular cleanup.

## What you will learn

After this module, you can:

- choose an official base image and pin it with a version tag or a digest;
- explain why `ENV` and `COPY` must never carry a secret into an image;
- pass a secret to a container at run time with `--env-file`;
- keep files out of the build context with `.dockerignore`;
- create a non-root user in a Dockerfile and switch to it with `USER`;
- read disk usage with `docker system df` and clean up with the `prune` commands.

## How the module is laid out

**Pinned Official Images** explains official images, tags and digests. **No Secrets And A Non-Root User** builds a small web application the wrong way, finds the secret and the root user in the image, and fixes both. **Keep The Host Clean** reads the disk usage of a host and shows what each `prune` command removes. After that part, a graded lab gives you a project with three problems to fix.

## Before you start

You need a shell on a machine with Docker Engine. You should be able to write a simple Dockerfile, build an image with `docker build -t`, and run a container with `-p` and `--name`.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. The images `python:3.14.10-slim`, `nginx:1.30.8-alpine` and `alpine:3.24.4` are already pulled, so builds that start from them need no network. You are logged in as `student`, who may run `docker` without `sudo`. Nothing in the playground is graded.

<!-- astrona:playground -->
