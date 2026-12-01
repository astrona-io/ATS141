---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**Creating `api-141-0101` again with `--network`.** The new container has a new ID. The check `api-connected` compares the ID with the one from the start of the lab and fails. Connect the running container with `docker network connect`.

**Swapping the arguments of `docker network connect`.** The network comes first, then the container. Swapped, Docker looks for a container named `shop-141-0101` and prints `No such container`.

**Starting the client without `--network`.** It lands on the default bridge, and `wget` prints `bad address 'api-141-0101'`. Remove it with `docker rm -f client-141-0101` and run it again with `--network shop-141-0101`.

**Using the image name in the URL.** `http://nginx` does not resolve. Docker's DNS server knows containers by their names and aliases, not by their images.

**A client without a long-running command.** `busybox:1.37.0` with no command runs `sh` and exits at once. The check `client-on-network` needs a running container, so give it `sleep 3600`.
