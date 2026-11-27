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
