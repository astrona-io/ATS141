# Summary

Docker Engine creates three networks: `bridge`, `host` and `none`. A container started without `--network` lands on the default `bridge` network. There it gets an IP address, but other containers cannot reach it by name: a lookup ends with `bad address`. Docker keeps this legacy behavior and recommends user-defined networks instead.

`docker network create` makes a user-defined bridge network with its own subnet. On such a network, Docker Engine runs an embedded DNS server at `127.0.0.11`. It answers each container's lookups with the addresses of the other containers on the same network, by container name or by a `--network-alias`. Containers talk to each other on container ports; `-p` is only for traffic from outside.

`docker run --network` attaches a new container, and `docker network connect` attaches a running one without creating it again. A container can be on several networks, with one address on each. `docker inspect` lists a container's networks, and `docker network inspect` lists a network's containers. `docker network disconnect` removes the connection, and `docker network rm` removes a network once no container is attached.

Key facts to remember:

- Name resolution needs a user-defined network shared by both containers.
- Use the container name or an alias, never the image name.
- `docker network connect <network> <container>`: the network comes first.
- Remove the containers before the network.

<!-- astrona:playground:destroy -->
