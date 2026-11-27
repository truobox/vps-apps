#!/bin/bash
# Build time: the official self-hosted Supabase files (pinned release) and their images.
# No .env and no keys here: every server generates its own on first boot (001_onboot).
# Adapted from digitalocean/droplet-1-clicks (MIT).
set -euo pipefail
# shellcheck source=/dev/null
. /usr/local/lib/truobox/lib.sh
APP_DIR=/opt/supabase
# app.json "version" is the upstream release: self-hosted/v<version> in supabase/supabase.
SUPABASE_REF="self-hosted/v${application_version:?application_version is not set}"

if ! command -v git >/dev/null 2>&1; then
  apt-get update -qq && apt-get install -y -qq git >/dev/null
fi

# Same layout as Supabase's own setup.sh: a copy of docker/ plus .supabase-version,
# so the official update.sh can upgrade it later. Kept as is on re-runs.
if [ ! -f "$APP_DIR/docker-compose.yml" ]; then
  info "$(t "Downloading Supabase's official configuration ($SUPABASE_REF)" "Descargando la configuración oficial de Supabase ($SUPABASE_REF)")"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  git clone --quiet --depth 1 --filter=blob:none --no-checkout --branch "$SUPABASE_REF" \
    https://github.com/supabase/supabase "$tmp/supabase"
  git -C "$tmp/supabase" sparse-checkout init --cone
  git -C "$tmp/supabase" sparse-checkout set docker
  git -C "$tmp/supabase" checkout --quiet
  mkdir -p "$APP_DIR"
  cp -a "$tmp/supabase/docker/." "$APP_DIR/"
  cat > "$APP_DIR/.supabase-version" <<EOM
# Supabase self-hosted version stamp. Managed by setup.sh / update.sh.
# Do not commit or edit by hand. Records the ref this deployment was based on.
ref=${SUPABASE_REF}
EOM
fi

fw_allow 80/tcp 443/tcp 443/udp

# Images go into the image now so first boot does not download them. .env.example only fills
# in compose variables for the pull; nothing from it is kept.
info "$(t "Downloading Supabase's images" "Descargando las imágenes de Supabase")"
(cd "$APP_DIR" && docker compose --env-file .env.example \
  -f docker-compose.yml -f docker-compose.override.yml pull -q)
# Used once on first boot by utils/add-new-auth-keys.sh to create the asymmetric keys.
docker pull -q node:22-alpine >/dev/null
