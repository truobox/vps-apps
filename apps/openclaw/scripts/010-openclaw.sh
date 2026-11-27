#!/bin/bash
# Build time: OpenClaw gateway behind Caddy, images pulled into the image.
# The gateway token is created on first boot; the AI provider key is added by the user (openclaw-setup).
# Adapted from digitalocean/droplet-1-clicks (MIT).
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
chmod 0755 /usr/local/bin/openclaw /usr/local/bin/openclaw-setup /usr/local/bin/openclaw-pair
fw_allow 80/tcp 443/tcp 443/udp
compose_pull /opt/openclaw
