**English** · [Español](DEVELOPER-GUIDE.es.md)

# Developer guide

How an app is put together, how to add a new one and how the images are built.

## Layout

```
install.sh                    universal installer: curl … | sudo bash -s -- <app>
packer/proxmox.pkr.hcl        builds the image of one app on Proxmox VE
common/
  files/                      copied to / for every app
    usr/local/lib/truobox/lib.sh   shared functions (secrets, domain, firewall, .env, language)
    usr/local/bin/truobox-domain   changes the domain of the apps behind Caddy
    etc/update-motd.d/00-truobox   header of the welcome message
  scripts/                    shared steps (Docker, firewall, image cleanup)
apps/<app>/
  app.json                    metadata: name, version, requirements, guide text (English + "es")
  scripts/NNN-*.sh            run while the image is built (in order). No secrets.
  files/                      copied to / as is
    var/lib/cloud/scripts/per-instance/001_onboot   first boot of each server
    etc/update-motd.d/99-one-click                  welcome message with the access details
_template/                    starting point for a new app
tests/e2e.sh                  end-to-end test of the installer in a container
```

## Lifecycle of an app

| When | What runs | What it does |
|---|---|---|
| Building the image | `commonScripts` from `app.json`, `014-ufw.sh`, `apps/<app>/scripts/*.sh`, `018-force-ssh-logout.sh`, `020-application-tag.sh`, `900-cleanup.sh` | Installs the app and pulls its images. **Never** generates secrets: anything left here is shared by every server created from the image. |
| First boot | `001_onboot` (cloud-init, once per server) | Generates passwords and keys, sets the domain, starts the app and releases SSH access. |
| Installing on an existing VPS | `install.sh <app>` | The same steps in the same order, without the forced firewall or the SSH lock, and runs `001_onboot` at the end. |

Rules:

- **Running again breaks nothing.** `001_onboot` uses `env_keep` so secrets are generated only once, and `env_put` for what may change (the domain).
- **Firewall**: open ports with `fw_allow`. Never `ufw --force enable` inside an app: on an existing VPS it could lock the owner out if SSH listens on another port.
- **`TRUOBOX_MODE`** is `image` while building the image and `install` with `install.sh`.
- **Text**: code and comments in English. What the customer reads is bilingual (see below).

## Languages

English is the default; Spanish is the option.

- **On the server**: the language is saved in `/etc/truobox/lang` (`en` or `es`). Images take it from `packer build -var lang=es`; `install.sh` from `TRUOBOX_LANG=es`, a previous install, or a `LANG=es_*` locale.
- **Scripts**: every message goes through `t "English" "Español"` from `lib.sh`, e.g. `info "$(t "Starting n8n" "Levantando n8n")"`.
- **MOTD**: `99-one-click` has one block per language: `if [ "$(cat /etc/truobox/lang 2>/dev/null)" = "es" ]; then … else … fi`.
- **Guides**: `app.json` holds the English text at the top level and the Spanish one in `"es"` (same keys: `what`, `installs`, `access`, `faq`, `keywords`). `make docs` writes `README.md` and `README.es.md` for each app.
- Spanish is neutral Latin American Spanish with "tú".

## Adding an app

```bash
make app NAME=myapp
```

1. Fill in `apps/myapp/app.json`, English and `"es"`. One key per line: `install.sh` reads it without `jq`.
2. Write the `docker-compose.yml` (or the install scripts) and adjust `scripts/010-myapp.sh`.
3. In `001_onboot`, generate that app's secrets and start it.
4. Write the welcome message in `99-one-click`, in both languages, with the same layout as the others.
5. `make docs` to generate its guides, `make lint` and `make test-myapp`.

## Testing

```bash
make lint                       # shellcheck every script
make test-n8n                   # installs n8n in an Ubuntu 24.04 container with its own Docker and checks HTTPS,
                                # that re-running the installer keeps the secrets, and the welcome message
make test-n8n TRUOBOX_LANG=es   # the same, with messages in Spanish
make validate-n8n               # validates the Packer template for n8n
```

`tests/e2e.sh` accepts `CHECK=https` (default), `CHECK=tcp:<port>`, `WAIT=<seconds>` and `E2E_SYSTEMD_SHIM=1` (runs sshd and fakes `systemctl`, for installers such as Coolify's: `make test-coolify E2E_SYSTEMD_SHIM=1 CHECK=tcp:8000 WAIT=180`). The container does not run systemd: anything that depends on systemd services has to be tested on a VM.

## Building images on Proxmox VE

You need a base template with cloud-init (Ubuntu 24.04 or Debian 12) that accepts an SSH key for root, and an API token allowed to clone and create templates.

```bash
export PKR_VAR_proxmox_url="https://pve.example.com:8006/api2/json"
export PKR_VAR_proxmox_token_id="packer@pve!build"
export PKR_VAR_proxmox_token_secret="..."
export PKR_VAR_proxmox_node="pve1"
export PKR_VAR_base_template="ubuntu-24.04-cloudinit"
export PKR_VAR_ssh_private_key_file="$HOME/.ssh/packer"
# optional: PKR_VAR_lang (en or es), PKR_VAR_storage_pool, PKR_VAR_bridge, PKR_VAR_proxmox_insecure_tls

make build-n8n
```

The result is a `truobox-n8n-<date>` template. Every VM created from it with cloud-init runs `001_onboot` on its first boot.

## Contributing

- One change per pull request, with `make lint`, `make docs` and the test of the app you touched.
- Don't edit `README.md`, `README.es.md`, `apps/*/README*.md` or `apps/*/install.sh` by hand: `make docs` generates them.
- If an app fails, open an issue with the operating system, the app and the installer output.
