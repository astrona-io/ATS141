---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`FROM python:3.14` or `FROM python:3.14.10`.** These tags are not pulled on this machine. Use exactly `python:3.14.10-slim`, the pinned image that is already there.

**Keeping `COPY . .` without a `.dockerignore` file.** The token file lands in `/app` again, and the check `no-secret` finds it. Copy only `app.py`, or list `token.env` in `.dockerignore`.

**Moving the token from `ENV` to `ARG`.** A build argument used in a step shows up in `docker history`. The token must not reach the build at all.

**`USER app` without creating the user.** The build succeeds, but the container fails to start with an error that the user `app` is not found. Add `RUN useradd --create-home --uid 10001 app` before `USER`.

**Rebuilding without removing the old container.** `docker run --name habits-141-0401` fails while a container with that name exists. Remove it with `docker rm -f habits-141-0401`, then run the new image.

**Forgetting `--env-file`.** The page then says `token=missing`. Start the container again with `--env-file habits-141-0401/token.env`.
