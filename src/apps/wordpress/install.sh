main() {
  docker_app_start
  ask_domain
  env_put DOMAIN "$DOMAIN"
  env_keep DB_PASSWORD "$(random_secret 16)"
  env_keep DB_ROOT_PASSWORD "$(random_secret 16)"
  write_compose
  write_caddyfile wordpress:80
  compose_up
  open_firewall 80/tcp 443/tcp 443/udp
  finish "https://$DOMAIN" "Abre la dirección y completa el asistente de WordPress (idioma, título y usuario administrador). Las claves de la base de datos están en $APP_DIR/.env."
}
