# Keep The Host Clean

Docker never deletes anything on its own. Every pulled image, every image you build, every stopped container, every volume and every build step stays on the disk until you remove it. On a build server or a laptop, this grows to many gigabytes, and a full disk stops Docker Engine from creating containers. This part reads the disk usage of a host and shows what each cleanup command removes.

## Read the disk usage

`docker system df` sums up the disk space that Docker uses, by type:

```sh
docker system df
```

```text
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          16        6         1.186GB   405MB (34%)
Containers      7         6         1.786MB   0B (0%)
Local Volumes   3         2         106.3MB   28.75MB (27%)
Build Cache     40        0         88.67MB   16.06MB
```

The numbers come from a host where other work runs, so yours will differ. `ACTIVE` counts the objects in use: images with at least one container, running containers, and volumes attached to a container. `RECLAIMABLE` is the space that a cleanup could free. `docker system df -v` lists every object with its size.

## Prune by type

Prune means: remove the objects of one type that nothing uses. Each type has its own command:

| Command | Removes by default | With `-a` / `--all` |
| --- | --- | --- |
| `docker container prune` | all stopped containers | — |
| `docker image prune` | dangling images | all images without a container |
| `docker volume prune` | anonymous volumes without a container | also unused named volumes |
| `docker network prune` | networks without a container | — |
| `docker builder prune` | dangling build cache | all build cache |

A dangling image is an image without a tag. It appears when you build a new image with the same tag as before: the old image loses its tag and shows as `<none>` in `docker image ls`.

Every prune command first asks for confirmation; `-f` (`--force`) skips the question, which is what scripts use. `--filter "until=24h"` limits containers, images, networks and build cache to objects older than 24 hours, so recent work stays.

## docker system prune

`docker system prune` runs several of these at once. Before it removes anything, it lists what it will remove and asks:

```sh
docker system prune
```

```text
WARNING! This will remove:
  - all stopped containers
  - all networks not used by at least one container
  - all dangling images
  - unused build cache

Are you sure you want to continue? [y/N] 
```

The default answer is `N`; answering `N` or pressing Enter removes nothing. Without options, the command keeps volumes and tagged images. Two options widen it, and the list in the question grows to match:

```sh
docker system prune -a --volumes
```

```text
WARNING! This will remove:
  - all stopped containers
  - all networks not used by at least one container
  - all anonymous volumes not used by at least one container
  - all images without at least one container associated to them
  - all build cache

Are you sure you want to continue? [y/N] 
```

Both outputs above end at the question; it was answered with `N`. `-a` removes every image that no container uses, so the next `docker run` or build has to pull its images again. On a machine without network access, that breaks every build that needs them.

![Diagram: what docker system prune removes, with and without -a and --volumes](images/prune-scope.svg)

The drawing shows the scope: the plain command removes stopped containers, unused networks, dangling images and unused build cache; `-a` adds all unused images, and `--volumes` adds anonymous volumes.

A safe routine is: remove what you know by name, then prune stopped containers and dangling images, and only prune images, volumes or the whole build cache when you know nothing needs them. Read the question before you answer `y`, because a pruned volume and its data cannot be restored.

## Common pitfalls

> [!WARNING]
> - `docker system prune -a` removes every image without a container, also base images you still need for builds.
> - `docker volume prune --all` and `docker system prune --volumes` delete data. Check `docker volume ls` first.
> - A stopped container keeps its image and its volumes in use. Remove the container first, or prune does not free them.
> - `-f` in a script removes without asking. Combine it with `--filter "until=24h"` or another filter.
