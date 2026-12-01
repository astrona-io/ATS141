# Networks And Name Resolution

An application made of several containers works only when the containers can talk to each other. Their IP addresses change every time Docker creates a container, so they should use names instead. This module shows why containers on Docker's default network cannot find each other by name, and how a network of your own makes it work.

## What you will learn

After this module, you can:

- list Docker's networks and explain what the default `bridge` network does;
- explain why a name lookup fails on the default `bridge` network;
- create a user-defined bridge network and start containers on it;
- connect a running container to a second network and disconnect it again;
- reach one container from another by its name and inspect who is on a network;
- remove a network and the containers on it.

## How the module is laid out

**The Default Bridge Network** starts two containers on the network Docker gives you and shows where it stops. **User-Defined Networks And Docker's DNS Server** creates a network of your own and explains how names resolve on it. **Connect, Inspect And Remove Networks** attaches a running container to a network, reads who is connected, and cleans up. After that part, a graded lab asks you to connect two containers by name.

## Before you start

You need a shell on a machine with Docker Engine and basic `docker` skills: run a container with `docker run -d --name`, list containers with `docker ps`, and run a command in a container with `docker exec`.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. The images `nginx:1.30.8-alpine`, `busybox:1.37.0` and `alpine:3.24.4` are already pulled. You are logged in as `student`, who may run `docker` without `sudo`. Nothing in the playground is graded.

<!-- astrona:playground -->
