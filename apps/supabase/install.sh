#!/usr/bin/env bash
# Instalador de Supabase para VPS con Ubuntu o Debian.
# https://github.com/truobox/vps-apps/tree/main/apps/supabase
#
# Uso:  curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/supabase/install.sh | sudo bash
#
# Archivo generado por scripts/build.mjs desde src/: no lo edites a mano.

APP_NAME="Supabase"
APP_SLUG="supabase"
MIN_RAM_MB=4096
MIN_DISK_GB=30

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
# HTTPS proxy in front of Supabase (Kong on 127.0.0.1:8000).
# Supabase itself runs from /opt/supabase/upstream/docker (official setup).
name: supabase-proxy
services:
  caddy:
    image: caddy:2
    restart: always
    network_mode: host
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy_data:/data
      - caddy_config:/config
volumes:
  caddy_data:
  caddy_config:
COMPOSE_EOF
}

# --- supabase ---
main() {
  docker_app_start
  ask_domain
  env_put DOMAIN "$DOMAIN"

  local sb="$APP_DIR/upstream"
  if [ ! -d "$sb" ]; then
    info "Descargando la configuración oficial de Supabase para Docker"
    git clone --depth 1 https://github.com/supabase/supabase "$sb"
  fi
  cd "$sb/docker"
  if [ ! -f .env ]; then
    cp .env.example .env
    info "Generando claves propias (JWT, anon, service_role y contraseñas) con el script oficial"
    sh ./utils/generate-keys.sh --update-env >/dev/null
  fi
  chmod 600 .env
  sed -i "s|^SITE_URL=.*|SITE_URL=https://$DOMAIN|; s|^API_EXTERNAL_URL=.*|API_EXTERNAL_URL=https://$DOMAIN|; s|^SUPABASE_PUBLIC_URL=.*|SUPABASE_PUBLIC_URL=https://$DOMAIN|" .env
  info "Levantando Supabase (la primera vez descarga varias imágenes)"
  docker compose pull -q
  docker compose up -d

  cd "$APP_DIR"
  write_compose
  write_caddyfile 127.0.0.1:8000
  compose_up
  open_firewall 80/tcp 443/tcp 443/udp
  finish "https://$DOMAIN" "Usuario y contraseña del panel: DASHBOARD_USERNAME y DASHBOARD_PASSWORD en $sb/docker/.env (ahí también están ANON_KEY y SERVICE_ROLE_KEY). El acceso es por HTTPS: si tienes firewall, no abras el puerto 8000."
}

main "$@"
