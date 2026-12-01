# Connect, Inspect And Remove Networks

Often a container already runs when you decide it should join a network. Removing it and creating it again would stop the service and lose anything not stored in a volume. This part connects a running container to a network, reads which containers are on a network, and removes everything cleanly.

## Connect a running container

Start the web server on the default bridge, as an old setup would have it, and create the network and the client:

```sh
docker run -d --name beacon-141-0101 nginx:1.30.8-alpine
docker network create orbit-141-0101
docker run -d --name probe-141-0101 --network orbit-141-0101 busybox:1.37.0 sleep 3600
```

```text
f3d305b8ad7f70846c517b6c867423ec32da924da068a4010016d13b3edcfbc5
0d9ee9297e0f1cc547ad845375d1beb32a6cf9f6d7e604608def99b5d7288746
e52bf071c3219b394f11c76bc70ab263f2d7fa2316b6de5059374b17522185e5
```

The three IDs are those of the web server, the network and the client. The client cannot reach `beacon-141-0101` yet, because the web server is only on the default bridge. `docker network connect` asks Docker Engine to add a second network interface to the running container:

```sh
docker network connect orbit-141-0101 beacon-141-0101
```

The command prints nothing when it works. The container keeps running, and its ID does not change. The client now gets the page; this is the first four lines:

```sh
docker exec probe-141-0101 wget -qO- http://beacon-141-0101
```

```text
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
```

## Inspect the connections

A container can be on several networks at once, with one IP address on each. Print the networks of the web server and its address on each:

```sh
docker inspect beacon-141-0101 --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{$v.IPAddress}}{{println}}{{end}}'
```

```text
bridge 172.17.0.4
orbit-141-0101 172.18.0.3
```

The other direction works too: `docker network inspect` lists the containers attached to a network.

```sh
docker network inspect orbit-141-0101 --format '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{println}}{{end}}'
```

```text
probe-141-0101 172.18.0.2/16
beacon-141-0101 172.18.0.3/16
```

Without `--format`, both commands print the full JSON document. The templates above pick out the fields you need most often.

![Diagram: a container on two networks after docker network connect](images/connect-second-network.svg)

The drawing shows the result. `beacon-141-0101` has one interface on the default bridge and one on `orbit-141-0101`; the client reaches it by name only through `orbit-141-0101`.

## Disconnect and remove

`docker network disconnect` removes the interface again. After it, the name no longer resolves for the client:

```sh
docker network disconnect orbit-141-0101 beacon-141-0101
docker exec probe-141-0101 wget -qO- -T 3 http://beacon-141-0101
```

```text
wget: bad address 'beacon-141-0101'
```

A network can only be removed when no container is attached. Try it while the client still runs:

```sh
docker network rm orbit-141-0101
```

```text
Error response from daemon: error while removing network: network orbit-141-0101 has active endpoints (name:"probe-141-0101" id:"6da9ed87694c")
```

An endpoint is the connection of one container to the network. Remove the containers first, then the network:

```sh
docker rm -f beacon-141-0101 probe-141-0101
docker network rm orbit-141-0101
```

```text
beacon-141-0101
probe-141-0101
orbit-141-0101
```

You can now create a network, attach new and running containers to it, check who is connected, and remove it. These are the same steps that Docker Compose performs for you when it starts an application.

## Common pitfalls

> [!WARNING]
> - `docker network connect` takes the network first and the container second. Swapping them makes Docker look for a container named like the network: `Error response from daemon: No such container: orbit-141-0101`.
> - Creating the container again with `docker run --network` gives a new container with a new ID. Use `docker network connect` when the running container must stay.
> - `docker network rm` fails while any container, running or stopped, is attached. Remove or disconnect the containers first.
