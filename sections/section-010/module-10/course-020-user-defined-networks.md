# User-Defined Networks And Docker's DNS Server

Containers on the default bridge network cannot find each other by name. A user-defined network fixes this. It is a network that you create yourself with `docker network create`. This part creates one, starts two containers on it, and explains how Docker resolves the names.

## Create a network

Create a network named `orbit-141-0101`:

```sh
docker network create orbit-141-0101
```

```text
449b40f5ca8973668fb3d33bb3476a4c563863775800519a3622165083506ecc
```

Docker Engine prints the full ID of the new network. Without `--driver`, it uses the `bridge` driver, so this is a user-defined bridge network on a new Linux bridge of its own. List it:

```sh
docker network ls --filter name=orbit
```

```text
NETWORK ID     NAME             DRIVER    SCOPE
449b40f5ca89   orbit-141-0101   bridge    local
```

Docker Engine also picked a free subnet for it. Show the driver and the IP address management (IPAM) settings, which hold the subnet and the gateway:

```sh
docker network inspect orbit-141-0101 --format '{{.Driver}} {{json .IPAM.Config}}'
```

```text
bridge [{"Subnet":"172.18.0.0/16","Gateway":"172.18.0.1"}]
```

The default bridge uses `172.17.0.0/16`, so this network took the next free range, `172.18.0.0/16`. The two networks are separate: a container only on one of them cannot reach a container only on the other.

## Start containers on the network

The `--network` option of `docker run` attaches a new container to a network. Start the web server and a client container that only sleeps, both on `orbit-141-0101`:

```sh
docker run -d --name beacon-141-0101 --network orbit-141-0101 nginx:1.30.8-alpine
docker run -d --name probe-141-0101 --network orbit-141-0101 busybox:1.37.0 sleep 3600
```

```text
2b55cfdebec2ca7b410baa69869144b3ec95146ac1bef078117ed313cdcfe3ff
97a45427e308c1f4387cddc941fc817e6d782601770a1940dac40500575863ae
```

Each `docker run -d` prints the ID of the new container. The client now reaches the web server by its name. Run `wget` inside the client with `docker exec`; the output below shows the first four lines of the page:

```sh
docker exec probe-141-0101 wget -qO- http://beacon-141-0101
```

```text
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
```

The same name works with `ping`, which also prints the address the name resolved to:

```sh
docker exec probe-141-0101 ping -c 2 beacon-141-0101
```

```text
PING beacon-141-0101 (172.18.0.2): 56 data bytes
64 bytes from 172.18.0.2: seq=0 ttl=64 time=0.077 ms
64 bytes from 172.18.0.2: seq=1 ttl=64 time=0.072 ms

--- beacon-141-0101 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.072/0.074/0.077 ms
```

## How the name resolves

On a user-defined network, Docker Engine runs an embedded Domain Name System (DNS) server, a small name server inside the daemon. Docker points each container at it through the container's `/etc/resolv.conf` file. On a user-defined network, the `nameserver` line of that file is:

```text
nameserver 127.0.0.11
```

That is the only line shown here; the file also has comments and search options. When a program in the container looks up `beacon-141-0101`, the request goes to `127.0.0.11`. Docker's DNS server knows every container on the networks that the asking container shares, and answers with the container's address on that network. Names it does not know, such as `docker.com`, it forwards to the DNS servers of the host.

Each container is known by its container name. You can add more names with `--network-alias`, so that several containers answer to a service name such as `api`:

```sh
docker run -d --name relay-141-0101 --network orbit-141-0101 --network-alias api busybox:1.37.0 httpd -f -p 80 -h /etc
docker exec probe-141-0101 wget -qO- -T 3 http://api/hostname
```

```text
fe728952ef1c74c328c83d23a83405d7a51097d7f24bdc3cb848036a7e0f59af
fe728952ef1c
```

The first line is the ID of the new container. The busybox `httpd` web server in `relay-141-0101` served its `/etc/hostname` file, which holds the short container ID. The client asked for `api` and reached `relay-141-0101`.

Remove the three containers and the network before you move on:

```sh
docker rm -f beacon-141-0101 probe-141-0101 relay-141-0101
docker network rm orbit-141-0101
```

```text
beacon-141-0101
probe-141-0101
relay-141-0101
orbit-141-0101
```

You now know how to build a network where containers find each other by name. The containers in this part were created on the network; the next question is what to do with a container that already runs somewhere else.

## Common pitfalls

> [!WARNING]
> - Names resolve only between containers that share a user-defined network. A container on the default bridge still gets `bad address`.
> - The name to use is the container name (or a network alias), not the image name: `beacon-141-0101`, not `nginx`.
> - Containers on one network talk to each other on the container port (`80` for nginx). Publishing a port with `-p` is only needed for traffic from outside Docker.
