#!/usr/bin/env bash
# Grades the lab inside its VM: one outcome by name, or every outcome.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-141-lab-010-04-01" ]] || { echo 'Refusing to run outside the lab VM ats-141-lab-010-04-01' >&2; exit 1; }
lab_directory="$(cd "$(dirname "$0")" && pwd)"
python3 "$lab_directory/testing/check.py" "$@"
