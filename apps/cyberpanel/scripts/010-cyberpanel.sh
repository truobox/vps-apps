#!/bin/bash
# Build time: only checks and firewall rules. CyberPanel itself is installed by 001_onboot on
# each server's first boot, because its official installer creates per-server secrets that must
# never be shared between servers built from the same image: the Django SECRET_KEY, the MariaDB
# root and panel database passwords (also written into Postfix, Dovecot and PowerDNS), the
# OpenLiteSpeed WebAdmin password, the self-signed certificates of :8090/:7080 and the server IP.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh

# Versions accepted by CyberPanel's official installer (cyberpanel.sh, x86_64 only).
# shellcheck source=/dev/null
. /etc/os-release
case "${ID}:${VERSION_ID}" in
  ubuntu:20.04|ubuntu:22.04|ubuntu:24.04|ubuntu:26.04) ;;
  *) die "$(t "CyberPanel only installs on Ubuntu 20.04, 22.04, 24.04 or 26.04 (or AlmaLinux 8, 9 and 10, which this installer does not cover). This VPS has ${PRETTY_NAME}." "CyberPanel solo se instala en Ubuntu 20.04, 22.04, 24.04 o 26.04 (o AlmaLinux 8, 9 y 10, que este instalador no cubre). Este VPS tiene ${PRETTY_NAME}.")" ;;
esac
[ "$(uname -m)" = "x86_64" ] || die "$(t "CyberPanel only runs on x86_64 servers (this one is $(uname -m))." "CyberPanel solo funciona en servidores x86_64 (este es $(uname -m)).")"

if [ "$TRUOBOX_MODE" = "install" ]; then
  if [ "$(env_get /opt/cyberpanel/.env INSTALL_STATUS)" != "ready" ]; then
    [ ! -d /usr/local/CyberCP ] || die "$(t "this server already has CyberPanel (or a half-finished installation attempt). Use a clean VPS." "este servidor ya tiene CyberPanel (o un intento de instalación que quedó a medias). Usa un VPS limpio.")"
    for panel in /usr/local/cpanel /usr/local/directadmin /usr/local/panel; do
      [ ! -d "$panel" ] || die "$(t "this server already has another control panel ($panel). CyberPanel needs a clean VPS." "este servidor ya tiene otro panel de control ($panel). CyberPanel necesita un VPS limpio.")"
    done
    if [ -n "$(ss -Hltn '( sport = :80 or sport = :443 )' 2>/dev/null)" ]; then
      die "$(t "ports 80 or 443 are already in use. CyberPanel ships its own web server (OpenLiteSpeed) and needs a clean VPS." "los puertos 80 o 443 ya están en uso. CyberPanel trae su propio servidor web (OpenLiteSpeed) y necesita un VPS limpio.")"
    fi
  fi
  if command -v docker >/dev/null 2>&1; then
    warn "$(t "this VPS has Docker. CyberPanel installs firewalld and its own web server; a clean VPS is recommended." "este VPS tiene Docker. CyberPanel instala firewalld y su propio servidor web; lo recomendado es un VPS limpio.")"
  fi
fi

# CyberPanel replaces ufw with firewalld and opens its own ports; these rules only cover the
# time before that, or a server where its firewall step did not run.
fw_allow 80/tcp 443/tcp 8090/tcp
