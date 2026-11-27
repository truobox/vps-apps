#!/usr/bin/env bash
# Instalador de Servidor de Minecraft para VPS con Ubuntu o Debian.
# https://github.com/truobox/vps-apps/tree/main/apps/minecraft
#
# Uso:  curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/minecraft/install.sh | sudo bash
#
# Archivo generado por scripts/build.mjs desde src/: no lo edites a mano.

APP_NAME="Servidor de Minecraft"
APP_SLUG="minecraft"
MIN_RAM_MB=2048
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
  minecraft:
    image: itzg/minecraft-server:latest
    restart: unless-stopped
    ports:
      - "25565:25565"
    environment:
      EULA: "TRUE"
      TYPE: ${SERVER_TYPE}
      VERSION: ${MC_VERSION}
      MOTD: ${SERVER_NAME}
      MAX_PLAYERS: ${MAX_PLAYERS}
      MODE: ${GAME_MODE}
      DIFFICULTY: ${DIFFICULTY}
      MEMORY: ${MEMORY}
      TZ: ${TIMEZONE}
      ENABLE_RCON: "true"
      RCON_PASSWORD: ${RCON_PASSWORD}
    volumes:
      - mc_data:/data
    stdin_open: true
    tty: true
volumes:
  mc_data:
COMPOSE_EOF
}

# --- minecraft ---
main() {
  docker_app_start
  # Java heap: about 75 % of RAM, leaving room for the system. At least 1G.
  local ram_mb default_mem
  ram_mb=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
  default_mem="$(( ram_mb * 3 / 4 / 1024 ))G"
  [ "$default_mem" != "0G" ] || default_mem="1G"
  ask SERVER_NAME "Nombre del servidor" "Mi servidor de Minecraft"
  ask SERVER_TYPE "Tipo (VANILLA, PAPER, FABRIC, FORGE)" "PAPER"
  ask MC_VERSION "Versión de Minecraft" "LATEST"
  ask MAX_PLAYERS "Máximo de jugadores" "20"
  ask GAME_MODE "Modo de juego (survival, creative, adventure)" "survival"
  ask DIFFICULTY "Dificultad (peaceful, easy, normal, hard)" "normal"
  ask MEMORY "Memoria para Java" "$default_mem"
  env_put SERVER_NAME "$SERVER_NAME"
  env_put SERVER_TYPE "$SERVER_TYPE"
  env_put MC_VERSION "$MC_VERSION"
  env_put MAX_PLAYERS "$MAX_PLAYERS"
  env_put GAME_MODE "$GAME_MODE"
  env_put DIFFICULTY "$DIFFICULTY"
  env_put MEMORY "$MEMORY"
  env_put TIMEZONE "$(server_tz)"
  env_keep RCON_PASSWORD "$(random_secret 16)"
  write_compose
  compose_up
  open_firewall 25565/tcp
  finish "$(public_ip):25565" "Consola del servidor: cd $APP_DIR && docker compose exec minecraft rcon-cli. El primer arranque tarda unos minutos mientras genera el mundo."
}

main "$@"
