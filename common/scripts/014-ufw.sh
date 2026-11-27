#!/bin/bash
# Image only: firewall on, SSH rate-limited. Each app opens its own ports with fw_allow.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
fw_enable
