[English](README.md) · **Español**

# Cómo instalar Portainer en un VPS (Docker, HTTPS, un comando)

**Portainer**: panel web para administrar contenedores, imágenes, volúmenes y redes de Docker. Esta es la receta con la que Truobox arma su VPS de Portainer en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con Portainer en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=portainer-es) eliges **Portainer** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **512 MB de RAM** y **5 GB** libres en disco.
- Un dominio o subdominio con un registro A hacia la IP del VPS. Si todavía no tienes uno, se usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80, 443 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- portainer
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Con el dominio de antemano, sin preguntas:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es DOMAIN=portainer.tudominio.com bash -s -- portainer
```

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh portainer
```

## Qué instala

- Docker y Docker Compose (si no están)
- Portainer CE (versión LTS)
- Caddy como proxy con certificado HTTPS automático

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

https://tu-dominio

Los datos de acceso también aparecen al conectarte por SSH.

## Usar tu propio dominio

Crea un registro A hacia la IP del VPS y corre:

```bash
truobox-domain portainer.tudominio.com
```

## Actualizar

```
cd /opt/portainer && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**No me deja crear el usuario administrador**
Portainer bloquea el alta si pasan 5 minutos sin crearlo. Corre `cd /opt/portainer && docker compose restart portainer` y vuelve a entrar.

**¿Puedo desplegar otras apps desde Portainer?**
Sí, desde Stacks pegas un docker-compose y lo levanta. Ojo: Caddy ya ocupa los puertos 80 y 443.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala Portainer y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de Portainer: https://docs.portainer.io/

Otras apps: [n8n](../n8n/README.es.md) · [Coolify](../coolify/README.es.md) · [WordPress](../wordpress/README.es.md) · [Supabase](../supabase/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [CyberPanel](../cyberpanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar Portainer en VPS · Portainer docker compose · Portainer con HTTPS · panel Docker web</sub>
