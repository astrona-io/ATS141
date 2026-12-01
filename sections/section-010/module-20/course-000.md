# The Compose File

Starting an application of three containers by hand takes a network, a volume and three long `docker run` commands, typed in the right order every time. Docker Compose replaces those commands with one file. This module shows what goes into that file and how Compose turns it into containers.

## What you will learn

After this module, you can:

- explain what Docker Compose is and what a Compose project is;
- write a `compose.yaml` file with services and images;
- publish ports and set environment variables for a service;
- mount a folder with a bind mount and keep data in a named volume;
- make one service start after another with `depends_on`;
- check a Compose file with `docker compose config`.

## How the module is laid out

**From docker run To A Compose File** shows why Compose exists and turns one `docker run` command into a first `compose.yaml`. **Services, Images, Ports And Environment** explains the main keys of a service and how Compose names what it creates. **Volumes And depends_on** adds a second service, storage and a start order. After that part, a graded lab asks you to write a Compose file of your own.

## Before you start

You need a shell on a machine with Docker Engine and the Compose plugin, and basic `docker` skills: run a container with `-d`, `-p` and `-e`, and remove it. It helps to know that containers on a user-defined network reach each other by name.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine and the Compose plugin. The images `nginx:1.30.8-alpine` and `redis:8.8.4-alpine` are already pulled, and the folder `demo-141-0201/html` holds a small web page. You are logged in as `student`, who may run `docker` without `sudo`. Nothing in the playground is graded.

<!-- astrona:playground -->
