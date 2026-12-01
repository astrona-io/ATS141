#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-141-lab-010-01-01" ]] || { echo 'Refusing to run outside the lab VM ats-141-lab-010-01-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student docker network create shop-141-0101
as_student docker network connect shop-141-0101 api-141-0101
as_student docker run -d --name client-141-0101 --network shop-141-0101 busybox:1.37.0 sleep 3600
as_student docker exec client-141-0101 wget -qO- http://api-141-0101 | head -4
