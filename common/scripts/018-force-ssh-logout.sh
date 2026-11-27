#!/bin/bash
# Image only: root cannot open a shell until 001_onboot finishes (it calls release_ssh),
# so nobody lands on a half-configured server.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
msg=$(t "Truobox: preparing your server. This can take a few minutes, please try again shortly." \
  "Truobox: preparando tu servidor. Puede tardar unos minutos, vuelve a intentar en un momento.")
cat >> /etc/ssh/sshd_config <<EOM
# truobox-first-boot-lock (removed by release_ssh)
Match User root
        ForceCommand echo "$msg"
EOM
