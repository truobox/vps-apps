#!/usr/bin/env bash
# Short link kept for compatibility: installs Servidor de Minecraft with the universal installer.
#   curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/minecraft/install.sh | sudo bash
set -euo pipefail
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | bash -s -- minecraft
