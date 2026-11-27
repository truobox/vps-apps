main() {
  docker_app_start
  ask_domain
  env_put DOMAIN "$DOMAIN"
  write_compose
  write_caddyfile portainer:9000
  compose_up
  open_firewall 80/tcp 443/tcp 443/udp
  finish "https://$DOMAIN" "Crea el usuario administrador en los próximos 5 minutos: después Portainer bloquea el alta por seguridad (si pasa, corre: cd $APP_DIR && docker compose restart portainer)."
}
