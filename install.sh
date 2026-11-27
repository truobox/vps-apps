#!/usr/bin/env bash
# Truobox 1-Click: installs an app on an existing Ubuntu or Debian VPS with the same scripts
# Truobox uses to build its images.
#
#   curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- n8n
#
# Variables: DOMAIN=app.example.com (skip the question), TRUOBOX_LANG=es (messages in Spanish),
# NONINTERACTIVE=1, TRUOBOX_REF=<branch or tag>, TRUOBOX_SRC=<local checkout> (development).
set -euo pipefail

REPO="truobox/vps-apps"
REF="${TRUOBOX_REF:-main}"
APP="${1:-${APP:-}}"

RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; RESET=$'\e[0m'
info() { printf '%s==>%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s!!%s %s\n' "$YELLOW" "$RESET" "$*" >&2; }
die()  { printf '%sError:%s %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

# Language: TRUOBOX_LANG, the one saved by a previous install, or the system locale; English by default.
if [ -z "${TRUOBOX_LANG:-}" ]; then
  TRUOBOX_LANG=$(cat /etc/truobox/lang 2>/dev/null || true)
  [ -n "$TRUOBOX_LANG" ] || case "${LC_ALL:-${LANG:-}}" in es*) TRUOBOX_LANG=es ;; esac
fi
[ "${TRUOBOX_LANG:-}" = "es" ] || TRUOBOX_LANG=en
export TRUOBOX_LANG
t() { if [ "$TRUOBOX_LANG" = "es" ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

[ "$(id -u)" -eq 0 ] || die "$(t "run the installer as root (or with sudo)." "corre el instalador como root (o con sudo).")"
[ -r /etc/os-release ] && . /etc/os-release
case "${ID:-}" in ubuntu|debian) ;; *) die "$(t "this installer supports Ubuntu and Debian (found ${PRETTY_NAME:-unknown})." "este instalador soporta Ubuntu y Debian (encontré ${PRETTY_NAME:-desconocido}).")" ;; esac

export DEBIAN_FRONTEND=noninteractive
if ! command -v curl >/dev/null 2>&1 || ! command -v openssl >/dev/null 2>&1; then
  apt-get update -qq && apt-get install -y -qq curl ca-certificates openssl >/dev/null
fi

SRC=$(mktemp -d)
trap 'rm -rf "$SRC"' EXIT
if [ -n "${TRUOBOX_SRC:-}" ]; then
  # Development: use a local checkout instead of downloading.
  cp -a "$TRUOBOX_SRC/." "$SRC/"
else
  info "$(t "Downloading the Truobox recipes ($REF)" "Descargando las recetas de Truobox ($REF)")"
  curl -fsSL "https://codeload.github.com/${REPO}/tar.gz/${REF}" | tar -xz -C "$SRC" --strip-components=1
fi

if [ -z "$APP" ] || [ ! -f "$SRC/apps/$APP/app.json" ]; then
  t "Available apps:" "Apps disponibles:"; echo; ls "$SRC/apps" | sed 's/^/  /'
  die "$(t "choose an app" "indica la app"): curl -fsSL https://raw.githubusercontent.com/${REPO}/main/install.sh | sudo bash -s -- <app>"
fi
APP_DIR_SRC="$SRC/apps/$APP"

# app.json is written by us with one key per line, so plain text parsing is enough (no jq needed).
json_str() { sed -n "s/^ *\"$1\": *\"\\(.*\\)\",\\{0,1\\}$/\\1/p" "$APP_DIR_SRC/app.json" | head -1; }
json_num() { sed -n "s/^ *\"$1\": *\\([0-9]*\\).*/\\1/p" "$APP_DIR_SRC/app.json" | head -1; }
json_list() { tr -d '\n' < "$APP_DIR_SRC/app.json" | sed -n "s/.*\"$1\": *\\[\\([^]]*\\)\\].*/\\1/p" | tr -d ' "' | tr ',' ' '; }

APP_NAME=$(json_str name)
MIN_RAM_MB=$(json_num minRamMB)
MIN_DISK_GB=$(json_num minDiskGB)
NEEDS_DOMAIN=$(grep -q '"needsDomain": *true' "$APP_DIR_SRC/app.json" && echo 1 || echo 0)
export application_name="$APP_NAME" application_version
application_version=$(json_str version)

ram_mb=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
disk_gb=$(df -Pk / | awk 'NR==2 {print int($4/1024/1024)}')
[ "$ram_mb" -ge $(( MIN_RAM_MB * 90 / 100 )) ] || warn "$(t "this VPS has ${ram_mb} MB of RAM and $APP_NAME needs at least ${MIN_RAM_MB} MB." "este VPS tiene ${ram_mb} MB de RAM y $APP_NAME pide al menos ${MIN_RAM_MB} MB.")"
[ "$disk_gb" -ge "$MIN_DISK_GB" ] || warn "$(t "${disk_gb} GB of disk left and $APP_NAME needs at least ${MIN_DISK_GB} GB." "quedan ${disk_gb} GB libres y $APP_NAME pide al menos ${MIN_DISK_GB} GB.")"

# Shared library and helper commands first: every other script sources lib.sh.
cp -a "$SRC/common/files/." /
chmod +x /usr/local/bin/truobox-* /etc/update-motd.d/00-truobox
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
save_lang

# Re-running on a server that already has this app keeps its domain (first boot reads it from .env).
ALREADY_INSTALLED=0
grep -qs "^APP_SLUG=\"$APP\"$" /var/lib/truobox/app.env && ALREADY_INSTALLED=1
if [ "$NEEDS_DOMAIN" = "1" ] && [ -z "${DOMAIN:-}" ] && [ "$ALREADY_INSTALLED" = "0" ]; then
  fallback=$(default_domain)
  if [ -r /dev/tty ] && [ "${NONINTERACTIVE:-0}" != "1" ]; then
    read -r -p "$(t "Domain for $APP_NAME (A record to $(public_ip); Enter to use $fallback): " "Dominio para $APP_NAME (registro A hacia $(public_ip); Enter para usar $fallback): ")" DOMAIN < /dev/tty || true
  fi
  DOMAIN="${DOMAIN:-$fallback}"
fi
export DOMAIN="${DOMAIN:-}" TRUOBOX_MODE=install

# Same order as the image build: app files, common scripts, app scripts, tag, first boot.
# The cloud-init per-instance folder is not copied: on an existing VPS first boot runs right here.
(cd "$APP_DIR_SRC/files" && find . -path ./var/lib/cloud -prune -o -type f -print | while read -r f; do
  install -D -m "$(stat -c '%a' "$f")" "$f" "/${f#./}"
done)
chmod +x /etc/update-motd.d/* 2>/dev/null || true

for s in $(json_list commonScripts); do bash "$SRC/common/scripts/$s"; done
for s in "$APP_DIR_SRC"/scripts/*.sh; do [ -e "$s" ] && bash "$s"; done
bash "$SRC/common/scripts/020-application-tag.sh"
bash "$APP_DIR_SRC/files/var/lib/cloud/scripts/per-instance/001_onboot"

echo
[ -x /etc/update-motd.d/99-one-click ] && /etc/update-motd.d/99-one-click
t "Rather not manage the server? Truobox VPS come with $APP_NAME installed in one click:" \
  "¿Prefieres no administrar el servidor? $APP_NAME viene instalado en un clic en los VPS de Truobox:"
echo
echo "  https://www.truobox.com/apps/"
