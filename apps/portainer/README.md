# Instalar Portainer en un VPS con un comando

Instalador para poner **Portainer**, panel web para administrar contenedores, imágenes, volúmenes y redes de Docker, en un VPS con Ubuntu o Debian, con certificado HTTPS automático. Está basado en la receta con la que Truobox instala Portainer en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **512 MB de RAM** y **5 GB de disco** libres.
- Un dominio o subdominio apuntando a la IP del VPS (registro A). Si todavía no tienes uno, el instalador usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80 y 443 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/portainer/install.sh | sudo bash
```

Para no responder preguntas, pasa el dominio de antemano:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/portainer/install.sh | sudo DOMAIN=portainer.tudominio.com bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/portainer/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Docker y Docker Compose (si no están)
- Portainer CE (versión LTS)
- Caddy como proxy con certificado HTTPS automático

Todo queda en `/opt/portainer`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/portainer/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

El [`docker-compose.yml`](docker-compose.yml) que se usa está en esta carpeta.

## Acceso

https://tu-dominio

## Actualizar

```
cd /opt/portainer && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**No me deja crear el usuario administrador**
Portainer bloquea el alta si pasan 5 minutos sin crearlo. Corre `cd /opt/portainer && docker compose restart portainer` y vuelve a entrar.

**¿Puedo desplegar otras apps desde Portainer?**
Sí, desde Stacks pegas un docker-compose y lo levanta. Ojo: Caddy ya ocupa los puertos 80 y 443.

## Portainer ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=portainer) eliges Portainer al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=portainer).

---

Documentación oficial de Portainer: https://docs.portainer.io/

Otros instaladores: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [OpenClaw](../openclaw/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar Portainer en VPS · Portainer docker compose · Portainer con HTTPS · panel Docker web</sub>
