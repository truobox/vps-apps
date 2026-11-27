#!/usr/bin/env bash
# Short link kept for compatibility: installs Supabase with the universal installer.
#   curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/supabase/install.sh | sudo bash
set -euo pipefail
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | bash -s -- supabase
