#!/bin/bash
# Image only: root cannot open a shell until 001_onboot finishes (it calls release_ssh),
# so nobody lands on a half-configured server.
set -euo pipefail
cat >> /etc/ssh/sshd_config <<'EOM'
Match User root
        ForceCommand echo "Truobox: preparing your server. This can take a few minutes, please try again shortly."
EOM
