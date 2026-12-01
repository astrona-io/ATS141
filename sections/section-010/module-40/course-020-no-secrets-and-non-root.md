# No Secrets And A Non-Root User

An image is easy to copy: anyone who can pull it can read every file and every setting in it. A password baked into an image therefore leaks to everyone who gets the image. A process that runs as root in a container also gets more power than it needs. This part builds a small web application the wrong way, shows both problems in the image, and fixes them.

## The application

The folder `~/beacon-141-0401` holds a small Python web server. Save this as `app.py`:

```python
import os
from http.server import BaseHTTPRequestHandler, HTTPServer


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        key = "set" if os.environ.get("BEACON_KEY") else "missing"
        body = f"beacon uid={os.getuid()} key={key}\n".encode()
        self.send_response(200)
        self.end_headers()
        self.wfile.write(body)


HTTPServer(("", 8000), Handler).serve_forever()
```

The server prints its user ID and whether the variable `BEACON_KEY` is set. Save the secret key as `beacon.env`:

```text
BEACON_KEY=k3y-141-0401
```

## The wrong way

This Dockerfile works, but it has two problems. Save it as `Dockerfile`:

```dockerfile
FROM python:3.14.10-slim
ENV BEACON_KEY=k3y-141-0401
WORKDIR /app
COPY . .
EXPOSE 8000
CMD ["python", "app.py"]
```

Build it with `-q`, which prints only the image ID:

```sh
docker build -q -t beacon-141-0401:0.1 .
```

```text
sha256:9cc7cd84749c4e5c0581046104208c77d6102fb158a81f97d29998c4a670fcca
```

`ENV` stores the variable in the image configuration. Anyone with the image can read it:

```sh
docker image inspect beacon-141-0401:0.1 --format '{{json .Config.Env}}'
```

```text
["PATH=/usr/local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","LANG=C.UTF-8","PYTHON_VERSION=3.14.10","PYTHON_SHA256=de414a57119abef52784d8993e341d53aed635fc2b05c2607d9f98a2c5b72032","BEACON_KEY=k3y-141-0401"]
```

`COPY . .` copies the whole build context, which is the folder passed to `docker build`. That includes `beacon.env` and the Dockerfile. Look inside a container of the image:

```sh
docker run --rm beacon-141-0401:0.1 sh -c 'ls /app; id; cat /app/beacon.env'
```

```text
Dockerfile
app.py
beacon.env
uid=0(root) gid=0(root) groups=0(root)
BEACON_KEY=k3y-141-0401
```

The key is in the image twice, and the process runs as root, user ID 0. Deleting the file in a later Dockerfile step does not help: every step is a layer, and the earlier layer still holds the file.

## Keep secrets out of the image

Remove `ENV BEACON_KEY` from the Dockerfile and pass the key when the container starts, with `--env-file` or `-e`. Copy only the files the application needs, here `COPY app.py .`, instead of the whole folder.

A `.dockerignore` file in the build context lists files that the build never sees, even with `COPY . .`. Save this as `.dockerignore`:

```text
beacon.env
.git
```

A secret that a build step itself needs, such as a token to download private packages, goes in with `RUN --mount=type=secret`. BuildKit mounts it only for that one step and never writes it to a layer.

## Run as a non-root user

The `USER` instruction sets the user for every later step and for the container's process. The user must exist in the image, so create it first. Save the fixed Dockerfile:

```dockerfile
FROM python:3.14.10-slim
RUN useradd --create-home --uid 10001 beacon
WORKDIR /app
COPY app.py .
USER beacon
EXPOSE 8000
CMD ["python", "app.py"]
```

`useradd` creates the user `beacon` with the fixed user ID `10001`. Build the new version and look at its history, newest step first, and at its configuration:

```sh
docker build -q -t beacon-141-0401:1.0 .
docker history --format '{{.CreatedBy}}' beacon-141-0401:1.0 | head -5
docker image inspect beacon-141-0401:1.0 --format '{{.Config.User}} {{json .Config.Env}}'
```

```text
sha256:c23b7fb47d97ef1645451d0b27fe628ebfb4725ac4bbe8d1836ad063682b23a5
CMD ["python" "app.py"]
EXPOSE 8000/tcp
USER beacon
COPY app.py . # buildkit
WORKDIR /app
beacon ["PATH=/usr/local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","LANG=C.UTF-8","PYTHON_VERSION=3.14.10","PYTHON_SHA256=de414a57119abef52784d8993e341d53aed635fc2b05c2607d9f98a2c5b72032"]
```

The image runs as `beacon` and holds no key. Start it with the key from the file, give the server two seconds to start, and check it:

```sh
docker run -d --name beacon-141-0401 -p 8083:8000 --env-file beacon.env beacon-141-0401:1.0
sleep 2
wget -qO- http://127.0.0.1:8083
docker exec beacon-141-0401 id
docker exec beacon-141-0401 ls -A /app
```

```text
c849222aa8634235dcc1d06d61540e44ec9ecbb945fcaa2db506a0bbfa441d6d
beacon uid=10001 key=set
uid=10001(beacon) gid=10001(beacon) groups=10001(beacon)
app.py
```

The process runs as user `10001`, has the key, and `/app` holds only `app.py`. The user in the image is a default; `docker run --user` overrides it:

```sh
docker run --rm --user 0 beacon-141-0401:1.0 id
```

```text
uid=0(root) gid=0(root) groups=0(root)
```

So `USER` protects against mistakes, not against someone who controls `docker run`.

![Diagram: the secret and the user in the wrong and in the fixed image](images/secret-and-user.svg)

The drawing compares both images: the wrong one carries the key in its configuration and in a layer and runs as root; the fixed one gets the key at run time and runs as `beacon`.

Remove the container and both images:

```sh
docker rm -f beacon-141-0401
docker image rm beacon-141-0401:1.0 beacon-141-0401:0.1
```

```text
beacon-141-0401
Untagged: beacon-141-0401:1.0
Deleted: sha256:c23b7fb47d97ef1645451d0b27fe628ebfb4725ac4bbe8d1836ad063682b23a5
Untagged: beacon-141-0401:0.1
Deleted: sha256:9cc7cd84749c4e5c0581046104208c77d6102fb158a81f97d29998c4a670fcca
```

The fixed image is safe to share: it holds only the application and the base, and it starts as an ordinary user. The last habit concerns the host that builds and runs such images.

## Common pitfalls

> [!WARNING]
> - `ENV`, `ARG` values and copied files all stay in the image. `docker image inspect` and `docker history` show them to anyone with the image.
> - `RUN rm secret.txt` in a later step does not remove the file from the earlier layer.
> - `USER` needs an existing user. Create it with `useradd` (Debian and Ubuntu bases) or `adduser -D` (Alpine bases) before the `USER` line.
> - Files from `COPY` belong to root. When the application must write to them, use `COPY --chown=beacon:beacon` instead of switching back to root.
