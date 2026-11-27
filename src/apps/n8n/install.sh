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
