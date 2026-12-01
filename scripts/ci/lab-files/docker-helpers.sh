#!/usr/bin/env bash
# Shared bootstrap helpers for the Docker labs and playgrounds. Every lab
# carries this file unchanged as bootstrap/helpers.sh (CI compares it with
# scripts/ci/lab-files/docker-helpers.sh). A playground has no helpers file
# in the VM, so its bootstrap/setup.sh carries a generated copy.
#
# The lab VM boots from the ubuntu-qcow2-image base image, which has no
# Docker Engine. prepare_vm removes the Kubernetes packages of that image,
# install_docker installs the pinned Docker Engine from Docker's own apt
# repository (docs.docker.com/engine/install/ubuntu), and preload pulls each
# lab image once by its pinned tag through a registry mirror, so the labs do
# not hit the Docker Hub pull limit.

# Pinned package versions from https://download.docker.com/linux/ubuntu
# (dists/noble/stable), checked 2026-12-01 for amd64 and arm64.
DOCKER_VERSION='5:29.10.1-1~ubuntu.24.04~noble'
CONTAINERD_VERSION='2.4.2-4~ubuntu.24.04~noble'
BUILDX_VERSION='0.39.1-1~ubuntu.24.04~noble'
COMPOSE_VERSION='5.8.1-1~ubuntu.24.04~noble'
# The lab registry image. Tag and index digest checked on Docker Hub
# 2026-12-01: registry:3.1.2 = sha256:82f6ff4a7f982960c8aa51617fea3aabc485df6e55cce80d22deb1de36f1bc3c
REGISTRY_IMAGE='registry:3.1.2'

retry() {
  local attempt
  for attempt in 1 2 3 4 5; do
    "$@" && return 0
    echo "retry $attempt: $*" >&2
    sleep $((attempt * 5))
  done
  return 1
}

apt_get() {
  sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq "$@"
}

# Remove the Kubernetes node packages of the base image, and point Docker
# Engine at a registry mirror before it is installed, so even the first
# `docker run hello-world` of the install lab avoids the Docker Hub limit.
prepare_vm() {
  sudo systemctl disable --now kubelet containerd >/dev/null 2>&1 || true
  apt_get purge -y --allow-change-held-packages kubeadm kubelet kubectl cri-tools kubernetes-cni containerd runc >/dev/null 2>&1 || true
  sudo rm -f /etc/apt/sources.list.d/kubernetes.list /etc/apt/sources.list.d/kubernetes.sources
  sudo rm -rf /etc/containerd /var/lib/containerd /etc/cni /opt/cni
  sudo install -d -m 0755 /etc/docker
  printf '{\n  "registry-mirrors": ["https://mirror.gcr.io"]\n}\n' | sudo tee /etc/docker/daemon.json >/dev/null
  getent passwd student >/dev/null || sudo useradd -m -s /bin/bash student
}

install_docker() {
  retry apt_get update
  retry apt_get install -y ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  retry sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
  retry apt_get update
  retry apt_get install -y "docker-ce=$DOCKER_VERSION" "docker-ce-cli=$DOCKER_VERSION" \
    "containerd.io=$CONTAINERD_VERSION" "docker-buildx-plugin=$BUILDX_VERSION" \
    "docker-compose-plugin=$COMPOSE_VERSION"
  sudo systemctl enable --now docker
  wait_for_docker
  # The learner runs docker without sudo, as after the Linux post-install steps.
  sudo usermod -aG docker student
}

wait_for_docker() {
  local attempt
  for attempt in $(seq 1 60); do
    sudo docker info >/dev/null 2>&1 && return 0
    sleep 2
  done
  echo 'Docker Engine did not start' >&2
  return 1
}

# Pull each image once by its pinned tag (never by digest, so the image keeps
# its tag in `docker image ls`).
preload() {
  local image
  for image in "$@"; do
    retry sudo docker pull -q "$image" >/dev/null
  done
}

# Run a command as the learner, in the learner's home directory.
as_student() {
  # sudo --chdir needs a sudoers CWD rule, which the base image lacks; cd in a shell.
  sudo -u student -H sh -c 'cd /home/student && exec "$@"' sh "$@"
}

# Write stdin to a file in the learner's home, owned by the learner.
student_file() {
  local path="/home/student/$1"
  sudo install -d -o student -g student "$(dirname "$path")"
  sudo tee "$path" >/dev/null
  sudo chown student:student "$path"
  sudo chmod "${2:-0644}" "$path"
}

# Start the lab registry on localhost:5000. With a user and a bcrypt hash it
# asks for a login (htpasswd), as most registries do.
start_registry() {
  local user="${1:-}" hash="${2:-}" auth=()
  if [[ -n "$user" ]]; then
    sudo install -d -m 0755 /opt/registry/auth
    printf '%s:%s\n' "$user" "$hash" | sudo tee /opt/registry/auth/htpasswd >/dev/null
    auth=(-v /opt/registry/auth:/auth:ro -e REGISTRY_AUTH=htpasswd
      -e REGISTRY_AUTH_HTPASSWD_REALM='Lab Registry' -e REGISTRY_AUTH_HTPASSWD_PATH=/auth/htpasswd)
  fi
  sudo docker rm -f registry >/dev/null 2>&1 || true
  sudo docker run -d --name registry --restart always -p 127.0.0.1:5000:5000 "${auth[@]}" "$REGISTRY_IMAGE" >/dev/null
  local attempt code
  for attempt in $(seq 1 30); do
    # 200 without a login, 401 with one: either way the registry answers.
    code=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:5000/v2/ || true)
    [[ "$code" == 200 || "$code" == 401 ]] && return 0
    sleep 2
  done
  echo 'The lab registry did not start' >&2
  return 1
}
