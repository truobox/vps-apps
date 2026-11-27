# Guía para desarrolladores

Cómo está armada una app, cómo se agrega una nueva y cómo se construyen las imágenes.

## Estructura

```
install.sh                    instalador universal: curl … | sudo bash -s -- <app>
packer/proxmox.pkr.hcl        construye la imagen de una app en Proxmox VE
common/
  files/                      se copia a / en todas las apps
    usr/local/lib/truobox/lib.sh   funciones compartidas (secretos, dominio, firewall, .env)
    usr/local/bin/truobox-domain   cambia el dominio de las apps detrás de Caddy
    etc/update-motd.d/00-truobox   cabecera del mensaje de bienvenida
  scripts/                    pasos compartidos (Docker, firewall, limpieza de la imagen)
apps/<app>/
  app.json                    metadatos: nombre, versión, requisitos, textos de la guía
  scripts/NNN-*.sh            se corre al armar la imagen (en orden). Sin claves.
  files/                      se copia a / tal cual
    var/lib/cloud/scripts/per-instance/001_onboot   primer arranque de cada servidor
    etc/update-motd.d/99-one-click                  bienvenida con los datos de acceso
_template/                    punto de partida para una app nueva
tests/e2e.sh                  prueba de punta a punta del instalador en un contenedor
```

## El ciclo de una app

| Momento | Qué corre | Qué hace |
|---|---|---|
| Armar la imagen | `commonScripts` de `app.json`, `014-ufw.sh`, `apps/<app>/scripts/*.sh`, `018-force-ssh-logout.sh`, `020-application-tag.sh`, `900-cleanup.sh` | Instala la app y descarga sus imágenes. **Nunca** genera claves: todo lo que quede aquí lo comparten todos los servidores creados desde la imagen. |
| Primer arranque | `001_onboot` (cloud-init, una vez por servidor) | Genera contraseñas y claves, define el dominio, levanta la app y libera el acceso SSH. |
| Instalar en un VPS existente | `install.sh <app>` | Los mismos pasos en el mismo orden, sin el firewall forzado ni el bloqueo de SSH, y corre `001_onboot` al final. |

Reglas:

- **Volver a correr no rompe nada.** `001_onboot` usa `env_keep` para que las claves se generen una sola vez y `env_put` para lo que sí puede cambiar (el dominio).
- **Firewall**: abre puertos con `fw_allow`. Nunca `ufw --force enable` dentro de una app: en un VPS existente podría dejar al dueño afuera si usa otro puerto para SSH.
- **`TRUOBOX_MODE`** vale `image` al armar la imagen e `install` con `install.sh`.
- **Textos**: código y comentarios en inglés; lo que lee el usuario (bienvenida, mensajes) en español neutro, con "tú".

## Agregar una app

```bash
make app NAME=miapp
```

1. Completa `apps/miapp/app.json`. Una clave por línea: `install.sh` lo lee sin `jq`.
2. Escribe el `docker-compose.yml` (o los scripts de instalación) y ajusta `scripts/010-miapp.sh`.
3. En `001_onboot` genera las claves de esa app y levántala.
4. Escribe la bienvenida en `99-one-click`, con el mismo formato que las demás.
5. `make docs` para generar su guía, `make lint` y `make test-miapp`.

## Probar

```bash
make lint            # shellcheck de todos los scripts
make test-n8n        # instala n8n en un contenedor Ubuntu 24.04 con su propio Docker y revisa HTTPS,
                     # que volver a correr el instalador no cambie las claves y la bienvenida
make validate-n8n    # valida la plantilla de Packer para n8n
```

`tests/e2e.sh` acepta `CHECK=https` (por defecto), `CHECK=tcp:<puerto>`, `WAIT=<segundos>` y `E2E_SYSTEMD_SHIM=1` (corre sshd y simula `systemctl`, para instaladores como el de Coolify: `make test-coolify E2E_SYSTEMD_SHIM=1 CHECK=tcp:8000 WAIT=180`). El contenedor no corre systemd: lo que dependa de servicios de systemd hay que probarlo en una VM.

## Construir imágenes en Proxmox VE

Necesitas una plantilla base con cloud-init (Ubuntu 24.04 o Debian 12) que acepte una llave SSH para root, y un token de API con permiso para clonar y crear plantillas.

```bash
export PKR_VAR_proxmox_url="https://pve.example.com:8006/api2/json"
export PKR_VAR_proxmox_token_id="packer@pve!build"
export PKR_VAR_proxmox_token_secret="..."
export PKR_VAR_proxmox_node="pve1"
export PKR_VAR_base_template="ubuntu-24.04-cloudinit"
export PKR_VAR_ssh_private_key_file="$HOME/.ssh/packer"
# opcionales: PKR_VAR_storage_pool, PKR_VAR_bridge, PKR_VAR_proxmox_insecure_tls

make build-n8n
```

El resultado es una plantilla `truobox-n8n-<fecha>`. Cada VM que se cree desde ella con cloud-init corre `001_onboot` en su primer arranque.

## Contribuir

- Un cambio por pull request, con `make lint`, `make docs` y la prueba de la app que tocaste.
- No edites a mano `README.md`, `apps/*/README.md` ni `apps/*/install.sh`: los genera `make docs`.
- Si una app falla, abre un issue con el sistema operativo, la app y la salida del instalador.
