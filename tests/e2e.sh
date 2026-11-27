#!/bin/bash
# End-to-end test of the one-command installer inside a privileged Debian/Ubuntu container
# with its own Docker daemon. Usage (from the repo root, on a machine with Docker):
#   docker run --rm --privileged -v vpsapps-e2e:/var/lib/docker -v "$PWD":/src:ro ubuntu:24.04 bash /src/tests/e2e.sh n8n
set -uo pipefail
APP="$1"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq && apt-get install -y -qq curl ca-certificates iproute2 openssl >/dev/null
# E2E_SYSTEMD_SHIM=1: for installers that check sshd/systemd (Coolify). The container has no systemd
# as PID 1, so run sshd and map systemctl to SysV `service`. Docker's address pool is preset so an
# installer that rewrites daemon.json does not need to restart dockerd.
if [ "${E2E_SYSTEMD_SHIM:-0}" = 1 ]; then
  apt-get install -y -qq openssh-server >/dev/null
  mkdir -p /run/sshd && /usr/sbin/sshd
  cat > /usr/local/bin/systemctl <<'SHIM'
#!/bin/sh
# Test-only shim: systemctl <action> <unit> -> service <unit> <action>.
action="$1"; shift
for a in "$@"; do case "$a" in -*) ;; *) unit="${a%.service}";; esac; done
case "$action" in
  start|stop|restart|reload) service "$unit" "$action" >/dev/null 2>&1 || true ;;
  is-active) service "$unit" status >/dev/null 2>&1 && echo active || { echo inactive; exit 3; } ;;
  enable|disable|daemon-reload|mask|unmask) : ;;
  *) : ;;
esac
SHIM
  chmod +x /usr/local/bin/systemctl
  mkdir -p /etc/docker
  echo '{"default-address-pools":[{"base":"10.0.0.0/8","size":24}]}' > /etc/docker/daemon.json
fi
curl -fsSL https://get.docker.com | sh >/dev/null 2>&1
(dockerd >/var/log/dockerd.log 2>&1 &)
for _ in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done

run() { TRUOBOX_SRC=/src DOMAIN=localhost NONINTERACTIVE=1 TIMEZONE=UTC bash /src/install.sh "$APP"; }
run > /tmp/install.log 2>&1; code=$?
echo "install exit=$code"; [ $code -eq 0 ] || { tail -30 /tmp/install.log; exit 1; }
sleep "${WAIT:-30}"
check="${CHECK:-https}"
if [ "$check" = https ]; then
  curl -sk -o /dev/null -w "HTTPS -> %{http_code} %{redirect_url}\n" --resolve localhost:443:127.0.0.1 https://localhost/
elif [ "${check%%:*}" = tcp ]; then
  timeout 5 bash -c "</dev/tcp/127.0.0.1/${check#tcp:}" && echo "port ${check#tcp:} open" || echo "port ${check#tcp:} CLOSED"
fi
before=$(md5sum /opt/*/.env 2>/dev/null | md5sum)
# Re-run without DOMAIN: must keep the domain and the secrets.
domain_before=$(grep -hs '^DOMAIN=' /opt/*/.env | head -1)
TRUOBOX_SRC=/src NONINTERACTIVE=1 TIMEZONE=UTC bash /src/install.sh "$APP" > /tmp/rerun.log 2>&1; code=$?
domain_after=$(grep -hs '^DOMAIN=' /opt/*/.env | head -1)
[ "$domain_before" = "$domain_after" ] && echo "domain kept" || echo "DOMAIN CHANGED: $domain_before -> $domain_after"; echo "re-run exit=$code"; [ $code -eq 0 ] || tail -20 /tmp/rerun.log
after=$(md5sum /opt/*/.env 2>/dev/null | md5sum)
[ "$before" = "$after" ] && echo "secrets kept" || echo "SECRETS CHANGED"
echo "language: $(cat /etc/truobox/lang)"
echo "--- MOTD"; /etc/update-motd.d/99-one-click | head -8
