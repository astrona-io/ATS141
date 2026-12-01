# Run An App With Docker Compose

A Compose file describes an application; the `docker compose` commands run it. Day to day you start the application, look at its containers and logs, run commands inside it, change a setting, and finally remove it with its data. This module walks through that life cycle and shows how environment files keep settings out of the Compose file.

## What you will learn

After this module, you can:

- start a Compose project in the background with `docker compose up -d`;
- list its containers with `docker compose ps` and read their output with `docker compose logs`;
- run a command in a service with `docker compose exec`;
- stop, start and remove a project, with or without its volumes;
- set Compose variables in a `.env` file and use them in `compose.yaml`;
- pass environment variables to a container with `env_file`.

## How the module is laid out

**Start And Watch A Project** starts a web server and a PostgreSQL database and reads their state and logs. **Work Inside And Remove A Project** runs commands in the database, stops and starts the project, and removes it with `docker compose down` and `down -v`. **Environment Files: .env And env_file** moves the port and the database settings into files. After that part, a graded lab asks you to run a project with environment files and remove an old one.

## Before you start

You need a shell on a machine with Docker Engine and the Compose plugin. You should be able to read a `compose.yaml` file with services, images, ports, volumes and `depends_on`.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine and the Compose plugin. The images `nginx:1.30.8-alpine`, `postgres:18.7-alpine` and `redis:8.8.4-alpine` are already pulled. You are logged in as `student`, who may run `docker` without `sudo`. Nothing in the playground is graded.

<!-- astrona:playground -->
