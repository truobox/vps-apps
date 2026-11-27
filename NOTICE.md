# Créditos

La estructura de este repositorio (una carpeta por app con `scripts/`, `files/`, primer arranque por cloud-init y mensaje de bienvenida) y partes de varias apps están adaptadas de [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks), publicado por DigitalOcean bajo licencia MIT (commit `cab63cf`, 27 de noviembre de 2026). Los archivos derivados llevan la línea `Adapted from digitalocean/droplet-1-clicks (MIT).` al principio.

Cambios principales respecto del original:

- Las imágenes se construyen en Proxmox VE con Packer HCL2 (`packer/proxmox.pkr.hcl`), no en DigitalOcean.
- Cada receta también se instala en cualquier VPS existente con `install.sh`, por el mismo camino que la imagen.
- Docker se instala con el llavero de apt (no con `apt-key`, que está obsoleto).
- Se quitaron las integraciones propias de DigitalOcean (agente del droplet, API de metadatos, inferencia y bases de datos administradas).
- Textos para el usuario en español.

Cada app instalada conserva su propia licencia.
