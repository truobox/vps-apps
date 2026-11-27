main() {
  require_root
  check_os
  check_resources "$MIN_RAM_MB" "$MIN_DISK_GB"
  if command -v docker >/dev/null 2>&1; then
    warn "este VPS ya tiene Docker. CyberPanel trae su propio servidor web y necesita los puertos 80 y 443 libres."
  fi
  install_base_packages
  prepare_dir
  env_keep ADMIN_PASSWORD "$(random_secret 12)"
  ADMIN_PASSWORD=$(env_get ADMIN_PASSWORD)
  info "Instalando CyberPanel con OpenLiteSpeed (tarda entre 10 y 20 minutos)"
  # Official installer, non-interactive: -v ols (OpenLiteSpeed), -a (Memcached and Redis), -p (admin password).
  curl -fsSL https://cyberpanel.net/install.sh -o /tmp/cyberpanel-install.sh
  sh /tmp/cyberpanel-install.sh -v ols -a -p "$ADMIN_PASSWORD"
  rm -f /tmp/cyberpanel-install.sh
  open_firewall 80/tcp 443/tcp 8090/tcp 21/tcp 25/tcp 587/tcp 465/tcp 110/tcp 143/tcp 993/tcp 53/tcp 53/udp
  finish "https://$(public_ip):8090" "Usuario: admin · Contraseña: ADMIN_PASSWORD en $APP_DIR/.env. El navegador avisará del certificado hasta que le asignes un dominio al panel."
}
