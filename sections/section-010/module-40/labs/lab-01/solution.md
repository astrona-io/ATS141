# Fix Three Problems In A Docker Project — Solution

You fix all three problems in the Dockerfile, then build and run the image once. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. The checks turn green after the build and the run.

## Step 1: read the Dockerfile

```sh
cd ~/habits-141-0401
cat Dockerfile
```

```text
FROM python
ENV API_TOKEN=s3cr3t-141-0401
WORKDIR /app
COPY . .
EXPOSE 8000
CMD ["python", "app.py"]
```

The three problems are in these lines:

- `FROM python` means `python:latest`, a tag that moves, and that image is not pulled on this machine.
- `ENV API_TOKEN=…` writes the token into the image configuration, and `COPY . .` copies `token.env` into `/app`.
- No `USER` line, so the process runs as root.

## Step 2: write the fixed Dockerfile (checks `pinned-base`, `no-secret`, `non-root`)

Save this as `Dockerfile` in `~/habits-141-0401`:

```dockerfile
FROM python:3.14.10-slim
RUN useradd --create-home --uid 10001 app
WORKDIR /app
COPY app.py .
USER app
EXPOSE 8000
CMD ["python", "app.py"]
```

The `ENV` line is gone, `COPY` names only `app.py`, and `useradd` creates the user `app` that `USER` switches to.

## Step 3: build the image (checks `pinned-base`, `no-secret`, `non-root`)

```sh
cd ~
docker build -t habits-141-0401:1.0 habits-141-0401
```

```text
#0 building with "default" instance using docker driver

#1 [internal] load build definition from Dockerfile
#1 transferring dockerfile: 243B done
#1 DONE 0.0s

#2 [internal] load metadata for docker.io/library/python:3.14.10-slim
#2 DONE 0.0s

#3 [internal] load .dockerignore
#3 transferring context: 2B done
#3 DONE 0.0s

#4 [internal] load build context
#4 transferring context: 571B done
#4 DONE 0.0s

#5 [1/4] FROM docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604
#5 resolve docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604 done
#5 DONE 0.0s

#6 [3/4] WORKDIR /app
#6 CACHED

#7 [2/4] RUN useradd --create-home --uid 10001 app
#7 CACHED

#8 [4/4] COPY app.py .
#8 CACHED

#9 exporting to image
#9 exporting layers done
#9 exporting manifest sha256:dc0ceda84e6ea7df9a045f2eeed7b8c2db48324dfa84862d39c9f0b462015323 done
#9 exporting config sha256:eccacd963bb627d1105d2c98781df40499c60dd0557b3223de65d4d595f2cbcf done
#9 exporting attestation manifest sha256:f7d44d5a790ea770a2a91bce23ab3c9d84696f39d5f49cf2717c65c428b2ba02 done
#9 exporting manifest list sha256:60fdfef7ef5752015fcd297e79c86410b8577c0c126225b15e25587d8cbc5ea8 done
#9 naming to docker.io/library/habits-141-0401:1.0 done
#9 unpacking to docker.io/library/habits-141-0401:1.0 0.0s done
#9 DONE 0.1s
```

This output comes from a repeated build, so steps 6 to 8 show `CACHED`. On your first build they run and print their own lines, and the hashes differ. Check the user and the environment of the image:

```sh
docker image inspect habits-141-0401:1.0 --format '{{.Config.User}} {{json .Config.Env}}'
```

```text
app ["PATH=/usr/local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","LANG=C.UTF-8","PYTHON_VERSION=3.14.10","PYTHON_SHA256=de414a57119abef52784d8993e341d53aed635fc2b05c2607d9f98a2c5b72032"]
```

The user is `app`, and no `API_TOKEN` is set.

## Step 4: run the container (checks `no-secret` and `non-root`)

```sh
docker run -d --name habits-141-0401 -p 8084:8000 --env-file habits-141-0401/token.env habits-141-0401:1.0
```

```text
155acf21c682a604128897e949a6e3b79829f58d9b32751ef5f94e63c7b6a505
```

Your container ID differs. Wait two seconds, then check the answer, the user and the files in `/app`:

```sh
wget -qO- http://127.0.0.1:8084
docker exec habits-141-0401 id
docker exec habits-141-0401 ls -A /app
```

```text
habits-141-0401 uid=10001 token=set
uid=10001(app) gid=10001(app) groups=10001(app)
app.py
```

## Step 5: submit

Watch the checks until every one is green:

```sh
astrona submit --watch
```

Then grade the lab for real. This ends the attempt:

```sh
astrona submit
```
