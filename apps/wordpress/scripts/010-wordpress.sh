#!/bin/bash
# Build time: WordPress (Apache + PHP) and MariaDB behind Caddy, images pulled into the image.
# Database passwords are created on first boot, never here.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
fw_allow 80/tcp 443/tcp 443/udp
# The WP-CLI image too (it lives in the "cli" profile, which a plain pull skips).
(cd /opt/wordpress && docker compose --profile cli pull -q 2>/dev/null)
