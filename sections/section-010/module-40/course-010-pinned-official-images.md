# Pinned Official Images

Every image starts from a base image named in its `FROM` line. Two questions decide whether that base is safe: who built it, and will the same name give the same image next month? This part answers both with official images and pinned tags.

## Official images

Docker Official Images are a curated set of images on Docker Hub, such as `python`, `nginx`, `postgres` and `alpine`. Docker reviews their Dockerfiles, they are rebuilt when security fixes appear, and their documentation lists every tag. Their names have no account part: `python` is short for `docker.io/library/python`. An image named `someone/python` belongs to the Docker Hub account `someone` and has none of these guarantees.

For a base image, prefer an official image, or an image from a vendor you trust that Docker Hub marks as a verified publisher.

## Tags move, digests do not

A tag is a name for one image version, such as `3.14.10-slim`. Without a tag, Docker uses `latest`, so `FROM python` means `FROM python:latest`. The publisher moves `latest` to every new release, and it can be a new major version. The same Dockerfile then builds a different image next month, and the application may break without any change in your code.

Pin a tag that names an exact version:

```dockerfile
FROM python:3.14.10-slim
```

`3.14.10` is the exact Python version, and `slim` is a variant with fewer packages than the full image. List the local copy:

```sh
docker image ls python
```

```text
IMAGE                 ID             DISK USAGE   CONTENT SIZE   EXTRA
python:3.14.10-slim   f57c4c23b985        203MB           46MB        
```

Even an exact tag can be moved, for example when the publisher rebuilds it with security fixes. A digest cannot: it is the SHA-256 hash of the image content, and a different image always has a different digest. Print the digest of the local image:

```sh
docker image inspect python:3.14.10-slim --format '{{index .RepoDigests 0}}'
```

```text
python@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604
```

You can name both in `FROM`. The tag stays readable for people, and Docker uses the digest:

```dockerfile
FROM python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604
```

A digest pin never gets security fixes on its own; you update it on purpose. Many teams pin the exact tag and let a tool propose digest updates.

![Diagram: a moving tag compared with a pinned tag and a digest](images/tags-and-digests.svg)

The drawing shows the difference: `latest` points to a new image after each release, while a pinned tag or a digest keeps the build on one image.

## Small bases

A smaller base image has fewer packages, so it downloads faster and has fewer programs that can have security holes. `slim` variants drop compilers and documentation, and `alpine` variants are built on Alpine Linux, which uses the musl C library instead of glibc. Some Python packages with compiled parts need extra work on Alpine, so `slim` is the usual first choice for Python.

You now know how to pick a base image that is trusted and stays the same. The image built on it still needs care with the files and settings you add.

## Common pitfalls

> [!WARNING]
> - `FROM python` and `FROM python:3` both move: the first to every release, the second to every 3.x release. Pin the full version.
> - Every `FROM` line counts, also the build stages of a multi-stage Dockerfile.
> - A name with an account part, such as `someone/python`, is not an official image, even if it looks like one.
> - A build on a machine without network access can only use base images that are already pulled, and with the exact tag that `FROM` names.
