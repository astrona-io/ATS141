#!/usr/bin/env bash
# Starting state of ats-141-lab-010-03-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload nginx:1.30.8-alpine postgres:18.7-alpine redis:8.8.4-alpine
student_file notes-141-0301/compose.yaml <<'EOF'
name: notes-141-0301
services:
  web:
    image: nginx:1.30.8-alpine
    ports:
      - "${WEB_PORT}:80"
    depends_on:
      - db
  db:
    image: postgres:18.7-alpine
    env_file: db.env
    volumes:
      - db-data:/var/lib/postgresql
volumes:
  db-data:
EOF
student_file old-141-0301/compose.yaml <<'EOF'
name: old-141-0301
services:
  cache:
    image: redis:8.8.4-alpine
    volumes:
      - old-data:/data
volumes:
  old-data:
EOF
as_student docker compose --project-directory old-141-0301 up -d
