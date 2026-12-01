#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-141-lab-010-04-01" ]] || { echo 'Refusing to run outside the lab VM ats-141-lab-010-04-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
student_file habits-141-0401/Dockerfile <<'EOF'
FROM python:3.14.10-slim
RUN useradd --create-home --uid 10001 app
WORKDIR /app
COPY app.py .
USER app
EXPOSE 8000
CMD ["python", "app.py"]
EOF
as_student docker build -t habits-141-0401:1.0 habits-141-0401
as_student docker run -d --name habits-141-0401 -p 8084:8000 --env-file habits-141-0401/token.env habits-141-0401:1.0
