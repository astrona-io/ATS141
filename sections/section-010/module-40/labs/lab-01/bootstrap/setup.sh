#!/usr/bin/env bash
# Starting state of ats-141-lab-010-04-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload python:3.14.10-slim
student_file habits-141-0401/app.py <<'EOF'
import os
from http.server import BaseHTTPRequestHandler, HTTPServer


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        token = "set" if os.environ.get("API_TOKEN") else "missing"
        body = f"habits-141-0401 uid={os.getuid()} token={token}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(body)


HTTPServer(("", 8000), Handler).serve_forever()
EOF
student_file habits-141-0401/Dockerfile <<'EOF'
FROM python
ENV API_TOKEN=s3cr3t-141-0401
WORKDIR /app
COPY . .
EXPOSE 8000
CMD ["python", "app.py"]
EOF
echo 'API_TOKEN=s3cr3t-141-0401' | student_file habits-141-0401/token.env 0600
