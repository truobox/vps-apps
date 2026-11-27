main() {
  require_root
  check_os
  check_resources "$MIN_RAM_MB" "$MIN_DISK_GB"
  install_base_packages
  prepare_dir
  info "Instalando Coolify con su instalador oficial (instala Docker, su proxy y los certificados)"
  # Since Coolify 4.6.0 the installer can pick a helper image version that does not exist;
  # pinning the helper to "latest" avoids it. The sed is a no-op once upstream fixes it.
  curl -fsSL https://cdn.coollabs.io/coolify/install.sh \
    | sed 's/^LATEST_HELPER_VERSION=\$(echo.*/LATEST_HELPER_VERSION=latest/' \
    | bash
  open_firewall 80/tcp 443/tcp 8000/tcp 6001/tcp 6002/tcp
  finish "http://$(public_ip):8000" "Crea la cuenta de administrador apenas entres: la primera cuenta creada queda como dueña. Después asigna un dominio a Coolify desde Settings para usarlo con HTTPS."
}
