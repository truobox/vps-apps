#!/bin/bash
# Build time: myapp behind Caddy, images pulled into the image. Secrets are created on first boot.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
fw_allow 80/tcp 443/tcp 443/udp
compose_pull /opt/myapp
