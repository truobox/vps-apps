#!/usr/bin/env bash
# Instalador de n8n para VPS con Ubuntu o Debian.
# https://github.com/truobox/vps-apps/tree/main/apps/n8n
#
# Uso:  curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/n8n/install.sh | sudo bash
#
# Archivo generado por scripts/build.mjs desde src/: no lo edites a mano.

APP_NAME="n8n"
APP_SLUG="n8n"
MIN_RAM_MB=1024
MIN_DISK_GB=10

# --- common.sh: shared helpers, inlined into every apps/<slug>/install.sh by scripts/build.mjs ---
set -euo pipefail

BOLD=$'\e[1m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; RED=$'\e[31m'; RESET=$'\e[0m'
info() { printf '%s==>%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s!!%s %s\n' "$YELLOW" "$RESET" "$*"; }
die()  { printf '%sError:%s %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

# Reads a value from the terminal even when the script arrives through `curl | bash`.
# Usage: ask VAR "Question" "default"
ask() {
  local var="$1" prompt="$2" default="${3:-}" answer=""
  if [ -n "${!var:-}" ]; then return 0; fi
  if [ -r /dev/tty ] && [ "${NONINTERACTIVE:-0}" != "1" ]; then
    read -r -p "$prompt${default:+ [$default]}: " answer < /dev/tty || true
  fi
  printf -v "$var" '%s' "${answer:-$default}"
}

random_secret() { openssl rand -hex "${1:-24}"; }

require_root() {
  [ "$(id -u)" -eq 0 ] || die "corre el instalador como root (o con sudo)."
}

check_os() {
  [ -r /etc/os-release ] || die "no se pudo detectar el sistema operativo."
  . /etc/os-release
  case "${ID:-}" in
    ubuntu|debian) ;;
    *) warn "probado en Ubuntu y Debian; tu sistema es ${PRETTY_NAME:-desconocido}. Se intenta igual." ;;
  esac
}

check_resources() {
  local min_ram_mb="$1" min_disk_gb="$2"
  local ram_mb disk_gb
  ram_mb=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
  disk_gb=$(df -Pk / | awk 'NR==2 {print int($4/1024/1024)}')
  # MemTotal reports a bit less than the nominal RAM, so allow a 10 % margin.
  if [ "$ram_mb" -lt $(( min_ram_mb * 90 / 100 )) ]; then
    warn "este VPS tiene ${ram_mb} MB de RAM y $APP_NAME pide al menos ${min_ram_mb} MB."
  fi
  if [ "$disk_gb" -lt "$min_disk_gb" ]; then
    warn "quedan ${disk_gb} GB libres en disco y $APP_NAME pide al menos ${min_disk_gb} GB."
  fi
}

install_base_packages() {
  info "Instalando paquetes base"
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq curl ca-certificates openssl git >/dev/null
}

install_docker() {
  if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
    info "Docker ya está instalado: $(docker --version)"
    return 0
  fi
  info "Instalando Docker con el instalador oficial (get.docker.com)"
  curl -fsSL https://get.docker.com | sh
  systemctl enable --now docker >/dev/null 2>&1 || true
}

public_ip() {
  curl -fsS4 --max-time 5 https://api.ipify.org 2>/dev/null \
    || hostname -I 2>/dev/null | awk '{print $1}'
}

# Asks for the domain. With no domain, uses <ip>.sslip.io so HTTPS works from minute one.
ask_domain() {
  local ip fallback
  ip=$(public_ip)
  fallback="${ip//./-}.sslip.io"
  ask DOMAIN "Dominio para $APP_NAME (apúntalo a ${ip} con un registro A; Enter para usar ${fallback})" "$fallback"
  DOMAIN="${DOMAIN#http://}"; DOMAIN="${DOMAIN#https://}"; DOMAIN="${DOMAIN%%/*}"
  [ -n "$DOMAIN" ] || die "hace falta un dominio."
}

open_firewall() {
  if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
    for port in "$@"; do ufw allow "$port" >/dev/null; done
    info "Firewall (ufw): abiertos $*"
  fi
}

write_caddyfile() {
  # $1 = upstream (host:port)
  cat > Caddyfile <<EOF
${DOMAIN} {
    reverse_proxy $1
}
EOF
}

prepare_dir() {
  APP_DIR="/opt/$APP_SLUG"
  mkdir -p "$APP_DIR"
  cd "$APP_DIR"
}

finish() {
  echo
  printf '%s%s está listo.%s\n' "$BOLD" "$APP_NAME" "$RESET"
  printf '  Acceso: %s\n' "$1"
  [ -n "${2:-}" ] && printf '  %s\n' "$2"
  printf '  Archivos y credenciales: %s\n' "$APP_DIR"
  echo
  echo "¿No quieres administrar el servidor? Pide $APP_NAME ya instalado en un VPS de Truobox:"
  echo "  https://www.truobox.com/apps/"
}

# .env helpers. Secrets are generated once and kept on re-runs, so running the installer again is safe.
env_keep() {
  touch .env && chmod 600 .env
  grep -q "^$1=" .env || printf '%s=%s\n' "$1" "$2" >> .env
}
env_put() {
  touch .env && chmod 600 .env
  if grep -q "^$1=" .env; then sed -i "s|^$1=.*|$1=$2|" .env; else printf '%s=%s\n' "$1" "$2" >> .env; fi
}
env_get() { grep "^$1=" .env | head -1 | cut -d= -f2-; }

compose_up() {
  info "Descargando imágenes y levantando $APP_NAME"
  docker compose pull -q
  docker compose up -d
}

server_tz() {
  timedatectl show -p Timezone --value 2>/dev/null || cat /etc/timezone 2>/dev/null || echo UTC
}

docker_app_start() {
  require_root
  check_os
  check_resources "$MIN_RAM_MB" "$MIN_DISK_GB"
  install_base_packages
  install_docker
  prepare_dir
}

write_compose() {
  cat > docker-compose.yml <<'COMPOSE_EOF'
services:
  caddy:
    image: caddy:2
    restart: always
    ports:
      - "80:80"
      - "443:443"
      - "443:443/udp"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy_data:/data
      - caddy_config:/config
    depends_on:
      - n8n
  n8n:
    image: n8nio/n8n:latest
    restart: always
    environment:
      - N8N_HOST=${DOMAIN}
      - N8N_PROTOCOL=https
      - WEBHOOK_URL=https://${DOMAIN}/
      - GENERIC_TIMEZONE=${TIMEZONE}
      - TZ=${TIMEZONE}
      - N8N_SECURE_COOKIE=true
      - N8N_ENCRYPTION_KEY=${N8N_ENCRYPTION_KEY}
    volumes:
      - n8n_data:/home/node/.n8n
volumes:
  caddy_data:
  caddy_config:
  n8n_data:
COMPOSE_EOF
}

# --- n8n ---
main() {
  docker_app_start
  ask_domain
  ask TIMEZONE "Zona horaria" "$(server_tz)"
  env_put DOMAIN "$DOMAIN"
  env_put TIMEZONE "$TIMEZONE"
  env_keep N8N_ENCRYPTION_KEY "$(random_secret 24)"
  write_compose
  write_caddyfile n8n:5678
  compose_up
  open_firewall 80/tcp 443/tcp 443/udp
  finish "https://$DOMAIN" "Al entrar, n8n te pide crear la cuenta de propietario. Guarda una copia de $APP_DIR/.env: sin N8N_ENCRYPTION_KEY no se pueden leer las credenciales guardadas."
}

main "$@"
