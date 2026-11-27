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
