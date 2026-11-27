#!/bin/bash
# Adapted from digitalocean/droplet-1-clicks (MIT).
# Build time: firewall, the truobox-coolify command and, on images, Coolify's images pulled in advance.
# Coolify itself is installed on first boot, so every server gets its own secrets, admin and SSH key.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh

chmod 755 /usr/local/bin/truobox-coolify
# 80/443 for the apps Coolify publishes (443/udp is HTTP/3), 8000 for the panel, 6001/6002 realtime.
fw_allow 80/tcp 443/tcp 443/udp 8000/tcp 6001/tcp 6002/tcp

# On an existing VPS the installer runs right after this script and pulls everything itself.
[ "$TRUOBOX_MODE" = "image" ] || exit 0

info "$(t "Downloading Coolify's images" "Descargando las imágenes de Coolify")"
cdn=https://cdn.coollabs.io/coolify
version=$(curl -fsSL "$cdn/versions.json" | jq -r '.stable.coolify.version')
[ -n "$version" ] && [ "$version" != "null" ] || die "$(t "could not read Coolify's version." "no pude leer la versión de Coolify.")"
images=$(curl -fsSL "$cdn/docker-compose.yml" | sed -n 's/^ *image: *"\{0,1\}\([^"]*\)"\{0,1\}$/\1/p')
# Same tags the installer uses on first boot (helper pinned to "latest", see truobox-coolify).
for image in "docker.io/coollabsio/coolify:${version}" docker.io/coollabsio/coolify-helper:latest $images; do
  docker pull -q "$image" >/dev/null
done
