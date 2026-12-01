---
title: Why Each Fix Works
order: 1
summary: Why the pinned tag, run-time secrets and USER solve the three problems.
---

# Why Each Fix Works

**The pinned base.** `FROM python` means `python:latest`. That tag moves with every release, so the same Dockerfile can build a different image later, and on this machine it is not even pulled. `python:3.14.10-slim` names one Python version, is an official image, and is already on the machine, so the build needs no network.

**The token at run time.** `ENV` stores its value in the image configuration, where `docker image inspect` and `docker history` show it to anyone with the image. `COPY . .` copies every file of the build context, `token.env` included. Without the `ENV` line and with `COPY app.py .`, the image holds no token. `--env-file token.env` sets `API_TOKEN` only in the running container.

**The non-root user.** Without `USER`, a container runs its process as root. `useradd --create-home --uid 10001 app` creates an ordinary user, and `USER app` makes every later step and the container's process run as it. The fixed user ID makes file permissions predictable.

**Order of the lines.** `RUN useradd` must come before `USER`, because creating a user needs root. `COPY` before `USER` leaves `app.py` owned by root, which is fine here, because the application only reads it.
