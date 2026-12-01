#!/usr/bin/env bash
# Starting state of ats-141-lab-010-02-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload nginx:1.30.8-alpine redis:8.8.4-alpine
echo '<h1>Compose lab 141-0201</h1>' | student_file web-141-0201/html/index.html
