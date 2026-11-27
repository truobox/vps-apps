main() {
  docker_app_start
  ask_domain
  ask TIMEZONE "Zona horaria" "$(server_tz)"
  env_put DOMAIN "$DOMAIN"
  env_put TIMEZONE "$TIMEZONE"
  env_keep GATEWAY_TOKEN "$(random_secret 24)"
  write_compose
  write_caddyfile openclaw-gateway:18789
  info "Descargando imágenes de $APP_NAME"
  docker compose pull -q

  # Gateway config: accept the HTTPS domain in the web UI and trust only Caddy (fixed IP in docker-compose.yml)
  # as the proxy that sets X-Forwarded-For. Merged into the existing file, so re-runs keep your settings.
  docker volume create openclaw_openclaw_config >/dev/null
  docker run --rm -e DOMAIN="$DOMAIN" -v openclaw_openclaw_config:/dest --user 0 --entrypoint node \
    ghcr.io/openclaw/openclaw:latest -e '
      const fs = require("fs"), f = "/dest/openclaw.json";
      const c = fs.existsSync(f) ? JSON.parse(fs.readFileSync(f, "utf8")) : {};
      const add = (arr, v) => Array.from(new Set([...(Array.isArray(arr) ? arr : []), v]));
      c.gateway ??= {};
      c.gateway.mode ??= "local";
      c.gateway.controlUi ??= {};
      c.gateway.controlUi.allowedOrigins = add(c.gateway.controlUi.allowedOrigins, "https://" + process.env.DOMAIN);
      c.gateway.trustedProxies = add(c.gateway.trustedProxies, "172.31.250.10");
      fs.mkdirSync("/dest/cron", { recursive: true });
      fs.writeFileSync(f, JSON.stringify(c, null, 2));
      fs.chownSync(f, 1000, 1000); fs.chownSync("/dest/cron", 1000, 1000); fs.chownSync("/dest", 1000, 1000);
    '

  docker compose up -d
  open_firewall 80/tcp 443/tcp 443/udp
  finish "https://$DOMAIN" "Token de acceso al gateway: GATEWAY_TOKEN en $APP_DIR/.env. Agrega la llave de tu proveedor de IA desde el panel de OpenClaw."
}
