#!/usr/bin/env bash
# Short link kept for compatibility: installs CyberPanel with the universal installer.
#   curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/cyberpanel/install.sh | sudo bash
set -euo pipefail
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | bash -s -- cyberpanel
