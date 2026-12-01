#!/usr/bin/env bash
# Starting state of ats-141-lab-010-01-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload nginx:1.30.8-alpine busybox:1.37.0
# api-141-0101 runs on the default bridge network only. Its ID is kept,
# so the grader can tell it from a container that was created again.
as_student docker run -d --name api-141-0101 nginx:1.30.8-alpine >/dev/null
sudo docker inspect -f '{{.Id}}' api-141-0101 | sudo tee /etc/astrona-141-0101-api >/dev/null
