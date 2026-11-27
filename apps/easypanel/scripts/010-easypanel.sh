#!/bin/bash
# Build time: EasyPanel images pulled into the image and firewall rules.
# `easypanel setup` is NOT run here: it initializes Docker Swarm (node id, CA, certificates)
# and creates the panel database, which must be unique to each server. That runs in 001_onboot.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh

EASYPANEL_IMAGE="easypanel/easypanel:latest"

already_set_up() { docker service inspect easypanel >/dev/null 2>&1; }

# On an existing VPS, stop before changing anything if another web server holds 80 or 443.
if [ "$TRUOBOX_MODE" = "install" ] && ! already_set_up \
  && grep -q . < <(ss -Hltn '( sport = :80 or sport = :443 )' 2>/dev/null); then
  die "$(t "ports 80 or 443 are already in use. EasyPanel needs both free (use a clean VPS)." "los puertos 80 o 443 ya están en uso. EasyPanel necesita ambos libres (usa un VPS limpio).")"
fi

info "$(t "Downloading EasyPanel" "Descargando EasyPanel")"
docker pull -q "$EASYPANEL_IMAGE" >/dev/null

# Traefik is the proxy EasyPanel deploys during setup; pulling the exact tag it references
# saves that download on first boot. Best effort: setup pulls it anyway if this misses.
traefik=$(docker run --rm --entrypoint sh "$EASYPANEL_IMAGE" \
  -c "grep -oE 'traefik:[0-9]+\.[0-9]+\.[0-9]+' /app/backend.js | sort -u | tail -1" 2>/dev/null || true)
if [ -n "$traefik" ]; then
  docker pull -q "$traefik" >/dev/null || warn "$(t "could not download $traefik; it will be downloaded on first boot." "no pude descargar $traefik; se descargará en el primer arranque.")"
fi

if [ "$TRUOBOX_MODE" = "image" ] && [ "$(docker info --format '{{.Swarm.LocalNodeState}}')" != "inactive" ]; then
  die "$(t "Docker Swarm is active during the image build; each server must create its own." "Docker Swarm está activo durante la construcción de la imagen; cada servidor debe crear el suyo.")"
fi

fw_allow 80/tcp 443/tcp 443/udp 3000/tcp
