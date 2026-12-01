# The Default Bridge Network

A web server in one container and a client in another container must exchange data. Before you build anything, it helps to see what Docker gives you without any setup. This part looks at the networks that exist on a fresh Docker host and shows what the default one can and cannot do.

## The networks Docker creates

A Docker network is a virtual network that Docker Engine creates on the host so that containers can send traffic to each other. Docker Engine (`dockerd`) creates three networks when it starts for the first time. List them:

```sh
docker network ls
```

```text
NETWORK ID     NAME      DRIVER    SCOPE
936c7c7f1192   bridge    bridge    local
a32e30266654   host      host      local
7dcd4f190c8d   none      null      local
```

The `DRIVER` column names the network driver, the part of Docker Engine that builds the network. The `bridge` driver creates a virtual switch on the host, called a Linux bridge, and plugs each container into it. The `host` network gives a container the host's own network stack, and `none` gives it no network at all. The `SCOPE` value `local` means the network exists only on this host.

When you run `docker run` without `--network`, Docker Engine attaches the container to the network named `bridge`. This is the default bridge network.

## Two containers on the default bridge

Start an nginx web server in the background. It gets an address on the default bridge network:

```sh
docker run -d --name beacon-141-0101 nginx:1.30.8-alpine
docker inspect beacon-141-0101 --format '{{.NetworkSettings.Networks.bridge.IPAddress}}'
```

```text
a02c5466f0b6496befebc5781b77cf3e97a7eeb1a7b6edcb2432a94161299ba7
172.17.0.2
```

Docker Engine gave the container the address `172.17.0.2` from the subnet `172.17.0.0/16` of the default bridge. Now start a second container from `busybox:1.37.0` and ask it to fetch the page by the container name:

```sh
docker run --rm busybox:1.37.0 wget -qO- -T 3 http://beacon-141-0101
```

```text
wget: bad address 'beacon-141-0101'
```

The request never left the client. `wget` asked for the IP address of `beacon-141-0101`, and nothing answered with one. On the default bridge network, Docker Engine does not resolve container names. The containers share a network, so the IP address `172.17.0.2` would work, but that address can change each time the container is created again.

![Diagram: name lookup on the default bridge network and on a user-defined network](images/default-vs-user-network.svg)

The drawing shows the difference this module builds up to. On the default bridge, a lookup of `beacon-141-0101` fails. On a user-defined network, Docker's DNS server at `127.0.0.11` answers with the container's address.

## Why the default network stays this way

The default bridge network is older than the name lookup feature, and Docker keeps its behavior for programs that depend on it. Docker's documentation names it a legacy network and recommends user-defined bridge networks for containers that must talk to each other. Old guides use `--link` to connect containers on the default bridge; that flag is legacy too, and you do not need it on a user-defined network.

Remove the web server before you move on:

```sh
docker rm -f beacon-141-0101
```

```text
beacon-141-0101
```

You now know the three networks Docker creates and why two containers on the default bridge cannot find each other by name. The open question is how to give them a network where names work.

## Common pitfalls

> [!WARNING]
> - `bad address` from `wget` or `ping` means the name did not resolve. It is not a firewall or port problem.
> - Do not hard-code a container's IP address from the default bridge. Docker Engine can give the container another address the next time it is created.
> - Containers that you start without `--network` all land on the default bridge network, even when they belong to different applications.
