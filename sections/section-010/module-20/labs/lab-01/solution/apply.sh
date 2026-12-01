#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-141-lab-010-02-01" ]] || { echo 'Refusing to run outside the lab VM ats-141-lab-010-02-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
student_file web-141-0201/compose.yaml <<'EOF'
name: web-141-0201
services:
  web:
    image: nginx:1.30.8-alpine
    ports:
      - "8081:80"
    volumes:
      - ./html:/usr/share/nginx/html:ro
    depends_on:
      - cache
  cache:
    image: redis:8.8.4-alpine
    volumes:
      - cache-data:/data
volumes:
  cache-data:
EOF
as_student docker compose --project-directory web-141-0201 up -d
