#!/bin/bash
# Build time: Minecraft server image pulled into the template. Settings, memory and the RCON
# password are created on first boot, because the image runs on a different size than it is built on.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
fw_allow 25565/tcp
compose_pull /opt/minecraft
