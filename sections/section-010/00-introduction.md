# Multi-Container Apps

Most real applications are not one program. A web server sends requests to an application, the application reads and writes a database, and a cache keeps answers that are asked for often. With Docker, each of these programs runs in its own container. The containers must find each other, start in the right order, and share settings without anyone typing long `docker run` commands by hand.

Docker gives you two tools for this. A user-defined network lets containers reach each other by name. Docker Compose describes all the containers of an application in one file and starts or removes them with one command.

In this section, you first connect containers on a network of your own. You then write a Compose file, run the application it describes, and pass settings with environment files. Finally, you learn the habits that keep images safe and a Docker host clean.

## What you will learn

The section moves from two containers on a network to a whole application:

- **Networks And Name Resolution.** Why containers on the default network cannot find each other by name, and how a user-defined bridge network with Docker's built-in DNS server fixes that.
- **The Compose File.** The `compose.yaml` file with its services, images, ports, environment variables, volumes and `depends_on`.
- **Run An App With Docker Compose.** `docker compose up -d`, `ps`, `logs`, `exec` and `down -v`, and how `.env` and `env_file` pass values to Compose and to containers.
- **Good Habits For Images And Hosts.** Official images with pinned tags, no secrets in images, a non-root `USER`, and cleaning a host with `docker system prune`.

## How this section works

Every module has a private playground: an Ubuntu 24.04 virtual machine with Docker Engine and the images of the module already pulled. Use it to run each command of the pages yourself. Nothing in a playground is graded.

Each module also has one graded lab that follows the part it practises. The lab gives you a task, and the platform checks the result on the lab machine. Each module ends with a knowledge check, and the section ends with a final quiz.

## By the end of this section

You will be able to:

- create a user-defined bridge network, connect containers to it, and reach a container by its name;
- write a `compose.yaml` file with several services, published ports, environment variables, volumes and `depends_on`;
- start, inspect, enter and remove a Compose project, with its volumes;
- set Compose variables in `.env` and container variables with `env_file`;
- build images from pinned official base images that run as a non-root user and hold no secrets;
- see how much space Docker uses and free it with `docker system prune`.
