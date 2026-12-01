---
title: Why Each Step Works
order: 1
summary: Why a user-defined network resolves names and why the running container is connected, not created again.
---

# Why Each Step Works

**A user-defined network.** On the default `bridge` network, Docker Engine does not resolve container names. On a network you create, it runs an embedded DNS server at `127.0.0.11` that knows every container on the network by name.

**`docker network connect` instead of a new container.** The task keeps `api-141-0101` running. `docker network connect` adds a second network interface to the running container, so its ID, its state and its data stay the same. The container stays on the default bridge too, which does no harm.

**`--network` on `docker run`.** The client is new, so it can join the network when it is created. A container that only runs `sleep 3600` stays up long enough for `docker exec`.

**The name in the URL.** `http://api-141-0101` uses the container name. Docker's DNS server answers with the address on the network that both containers share, and nginx answers on its container port `80`; no `-p` is needed between containers.
