# Credits

The structure of this repository (one folder per app with `scripts/`, `files/`, first boot through cloud-init and a welcome message) and parts of several apps are adapted from [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks), published by DigitalOcean under the MIT license (commit `cab63cf`, November 27, 2026). Derived files carry the line `Adapted from digitalocean/droplet-1-clicks (MIT).` at the top.

Main changes from the original:

- Images are built on Proxmox VE with Packer HCL2 (`packer/proxmox.pkr.hcl`), not on DigitalOcean.
- Every recipe can also be installed on any existing VPS with `install.sh`, through the same steps as the image.
- Docker is installed with an apt keyring (not with the deprecated `apt-key`).
- DigitalOcean-specific integrations were removed (droplet agent, metadata API, inference and managed databases).
- Customer-facing messages in English and Spanish (`TRUOBOX_LANG=es`).

Each installed app keeps its own license.

---

**Créditos (español):** la estructura y partes de varias apps están adaptadas de [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks) (MIT, commit `cab63cf`). Cada app instalada conserva su propia licencia.
