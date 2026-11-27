#!/usr/bin/env bash
# Instalador de CyberPanel para VPS con Ubuntu o Debian.
# https://github.com/truobox/vps-apps/tree/main/apps/cyberpanel
#
# Uso:  curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/cyberpanel/install.sh | sudo bash
#
# Archivo generado por scripts/build.mjs desde src/: no lo edites a mano.

APP_NAME="CyberPanel"
APP_SLUG="cyberpanel"
MIN_RAM_MB=2048
MIN_DISK_GB=20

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

# --- cyberpanel ---
main() {
  require_root
  check_os
  check_resources "$MIN_RAM_MB" "$MIN_DISK_GB"
  if command -v docker >/dev/null 2>&1; then
    warn "este VPS ya tiene Docker. CyberPanel trae su propio servidor web y necesita los puertos 80 y 443 libres."
  fi
  install_base_packages
  prepare_dir
  env_keep ADMIN_PASSWORD "$(random_secret 12)"
  ADMIN_PASSWORD=$(env_get ADMIN_PASSWORD)
  info "Instalando CyberPanel con OpenLiteSpeed (tarda entre 10 y 20 minutos)"
  # Official installer, non-interactive: -v ols (OpenLiteSpeed), -a (Memcached and Redis), -p (admin password).
  curl -fsSL https://cyberpanel.net/install.sh -o /tmp/cyberpanel-install.sh
  sh /tmp/cyberpanel-install.sh -v ols -a -p "$ADMIN_PASSWORD"
  rm -f /tmp/cyberpanel-install.sh
  open_firewall 80/tcp 443/tcp 8090/tcp 21/tcp 25/tcp 587/tcp 465/tcp 110/tcp 143/tcp 993/tcp 53/tcp 53/udp
  finish "https://$(public_ip):8090" "Usuario: admin · Contraseña: ADMIN_PASSWORD en $APP_DIR/.env. El navegador avisará del certificado hasta que le asignes un dominio al panel."
}

main "$@"
