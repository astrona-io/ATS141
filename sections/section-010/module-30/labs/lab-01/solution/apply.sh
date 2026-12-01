#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-141-lab-010-03-01" ]] || { echo 'Refusing to run outside the lab VM ats-141-lab-010-03-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
echo 'WEB_PORT=8082' | student_file notes-141-0301/.env
printf 'POSTGRES_PASSWORD=notes-secret-141\nPOSTGRES_DB=notes\n' | student_file notes-141-0301/db.env 0600
as_student docker compose --project-directory notes-141-0301 up -d
# Wait for the final server: during its first start the image runs a
# temporary server that does not listen on TCP.
for attempt in $(seq 1 60); do
  as_student docker compose --project-directory notes-141-0301 exec -T db pg_isready -h 127.0.0.1 -U postgres >/dev/null 2>&1 && break
  sleep 2
done
as_student docker compose --project-directory notes-141-0301 exec -T db psql -U postgres -d notes -c 'CREATE TABLE notes (id serial PRIMARY KEY, body text);'
as_student docker compose --project-directory old-141-0301 down -v
