#!/bin/bash
# Docker Engine + Compose plugin from Docker's official repository (keyring, not the deprecated apt-key).
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  info "Docker ya está instalado: $(docker --version)"
  exit 0
fi

. /etc/os-release
case "$ID" in ubuntu|debian) ;; *) die "este instalador soporta Ubuntu y Debian (encontré $ID)." ;; esac

info "Instalando Docker Engine"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq ca-certificates curl gnupg >/dev/null
install -m 0755 -d /etc/apt/keyrings
curl -fsSL "https://download.docker.com/linux/${ID}/gpg" -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/${ID} ${VERSION_CODENAME} stable" \
  > /etc/apt/sources.list.d/docker.list
apt-get update -qq
apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin >/dev/null

# Log rotation so container logs never fill the disk.
mkdir -p /etc/docker
[ -f /etc/docker/daemon.json ] || cat > /etc/docker/daemon.json <<'JSON'
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "10m", "max-file": "3" }
}
JSON
systemctl enable docker >/dev/null 2>&1 || true
systemctl restart docker 2>/dev/null || true
docker compose version
