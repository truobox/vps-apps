main() {
  docker_app_start
  if ss -ltn '( sport = :80 or sport = :443 )' 2>/dev/null | grep -q LISTEN; then
    die "los puertos 80 o 443 ya están en uso. EasyPanel necesita ambos libres (usa un VPS limpio)."
  fi
  info "Instalando EasyPanel con su contenedor oficial de instalación"
  docker run --rm \
    -v /etc/easypanel:/etc/easypanel \
    -v /var/run/docker.sock:/var/run/docker.sock:ro \
    easypanel/easypanel setup
  open_firewall 80/tcp 443/tcp 3000/tcp
  finish "http://$(public_ip):3000" "Crea tu usuario al entrar. Después asigna un dominio al panel desde Settings para usarlo con HTTPS y cierra el puerto 3000."
}
