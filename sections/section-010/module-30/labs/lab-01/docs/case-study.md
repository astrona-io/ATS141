---
title: Starting Environment
---
# Starting Environment

The lab is one Ubuntu 24.04 virtual machine with Docker Engine and the Compose plugin. You are logged in as `student`, who may run `docker` without `sudo`. The folder `/home/student/notes-141-0301` holds `compose.yaml` for the project `notes-141-0301`, without `.env` or `db.env`. The project `old-141-0301` from `/home/student/old-141-0301` runs one `redis:8.8.4-alpine` container with the named volume `old-141-0301_old-data`. The images `nginx:1.30.8-alpine`, `postgres:18.7-alpine` and `redis:8.8.4-alpine` are already pulled.
