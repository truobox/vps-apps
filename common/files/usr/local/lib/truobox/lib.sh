# shellcheck shell=bash
# Truobox 1-Click shared library.
# Sourced by app scripts (build time) and by 001_onboot (first boot).
# Copied to /usr/local/lib/truobox/lib.sh on every image and every one-command install.

GREEN=$'\e[32m'; YELLOW=$'\e[33m'; RED=$'\e[31m'; RESET=$'\e[0m'
info() { printf '%s==>%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s!!%s %s\n' "$YELLOW" "$RESET" "$*" >&2; }
die()  { printf '%sError:%s %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

# "image" while Packer builds a Truobox image, "install" when run by install.sh on an existing VPS.
TRUOBOX_MODE="${TRUOBOX_MODE:-image}"
TRUOBOX_STATE=/var/lib/truobox

# Language of what the customer reads (messages, MOTD): "en" (default) or "es".
# Chosen at build time (packer -var lang=es) or by install.sh (TRUOBOX_LANG=es), saved in /etc/truobox/lang.
TRUOBOX_LANG="${TRUOBOX_LANG:-$(cat /etc/truobox/lang 2>/dev/null || true)}"
[ "$TRUOBOX_LANG" = "es" ] || TRUOBOX_LANG=en
# t "English text" "Texto en español": prints the one for this server's language.
t() { if [ "$TRUOBOX_LANG" = "es" ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
save_lang() { mkdir -p /etc/truobox && echo "$TRUOBOX_LANG" > /etc/truobox/lang; }

random_secret() { openssl rand -hex "${1:-24}"; }

public_ip() {
  curl -fsS4 --max-time 5 https://api.ipify.org 2>/dev/null \
    || hostname -I 2>/dev/null | awk '{print $1}'
}

# Default hostname with a valid certificate before the customer points a domain: 203-0-113-10.sslip.io
default_domain() { local ip; ip=$(public_ip); echo "${ip//./-}.sslip.io"; }

# Firewall: on images ufw is enabled with SSH rate-limited. On an existing VPS rules are only
# added if ufw is already active, so the installer never locks anyone out of a custom SSH port.
fw_allow() {
  command -v ufw >/dev/null 2>&1 || return 0
  if [ "$TRUOBOX_MODE" = "image" ]; then
    for rule in "$@"; do ufw allow "$rule" >/dev/null; done
  elif ufw status 2>/dev/null | grep -q "Status: active"; then
    for rule in "$@"; do ufw allow "$rule" >/dev/null; done
  fi
}
fw_enable() {
  [ "$TRUOBOX_MODE" = "image" ] || return 0
  command -v ufw >/dev/null 2>&1 || apt-get install -y -qq ufw >/dev/null
  ufw limit ssh/tcp >/dev/null
  ufw --force enable >/dev/null
}

# .env helpers: secrets are generated once and kept on re-runs.
env_keep() {
  local file="$1" key="$2" value="$3"
  touch "$file" && chmod 600 "$file"
  grep -q "^${key}=" "$file" || printf '%s=%s\n' "$key" "$value" >> "$file"
}
env_put() {
  local file="$1" key="$2" value="$3"
  touch "$file" && chmod 600 "$file"
  if grep -q "^${key}=" "$file"; then sed -i "s|^${key}=.*|${key}=${value}|" "$file"
  else printf '%s=%s\n' "$key" "$value" >> "$file"; fi
}
env_get() { grep "^$2=" "$1" 2>/dev/null | head -1 | cut -d= -f2-; }

# Caddy site for a domain in front of an upstream (host:port).
write_caddyfile() {
  local file="$1" domain="$2" upstream="$3"
  cat > "$file" <<EOF
${domain} {
    reverse_proxy ${upstream}
}
EOF
}

# Remembers how this server was set up so `truobox-domain` and the MOTD can read it.
save_app_state() {
  mkdir -p "$TRUOBOX_STATE"
  cat > "$TRUOBOX_STATE/app.env" <<EOF
APP_NAME="${APP_NAME}"
APP_SLUG="${APP_SLUG}"
APP_DIR="${APP_DIR:-}"
CADDY_UPSTREAM="${CADDY_UPSTREAM:-}"
EOF
}

# Image only: lets root log in again once first boot finished (see common/scripts/018-force-ssh-logout.sh).
release_ssh() {
  if grep -q "^# truobox-first-boot-lock" /etc/ssh/sshd_config 2>/dev/null; then
    sed -i -e '/^# truobox-first-boot-lock/,+2d' /etc/ssh/sshd_config
    systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null || true
  fi
}

# Pulls the images of a compose project at build time, so first boot does not download anything.
# Variables in the compose file are not set yet (secrets are created on first boot), hence 2>/dev/null.
compose_pull() { (cd "$1" && docker compose pull -q 2>/dev/null); }

# Domain chosen by the customer (DOMAIN env), the one already saved, or <ip>.sslip.io.
resolve_domain() {
  local env_file="$1" d="${DOMAIN:-}"
  [ -n "$d" ] || d=$(env_get "$env_file" DOMAIN)
  [ -n "$d" ] || d=$(default_domain)
  d="${d#http://}"; d="${d#https://}"; d="${d%%/*}"
  echo "$d"
}

server_tz() { timedatectl show -p Timezone --value 2>/dev/null || cat /etc/timezone 2>/dev/null || echo UTC; }
