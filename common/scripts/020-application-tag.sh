#!/bin/bash
# Records what this image is, for support and for the MOTD.
set -euo pipefail
. /etc/os-release
mkdir -p /var/lib/truobox
cat > /var/lib/truobox/application.info <<EOM
application_name="${application_name:-}"
application_version="${application_version:-}"
build_date="$(date +%Y-%m-%d)"
distro="${ID}"
distro_release="${VERSION_ID}"
distro_codename="${VERSION_CODENAME:-}"
distro_arch="$(uname -m)"
EOM
