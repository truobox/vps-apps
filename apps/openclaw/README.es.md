[English](README.md) · **Español**

# Cómo instalar OpenClaw en un VPS (Docker, HTTPS, un comando)

**OpenClaw**: asistente de IA personal que corre en tu propio servidor y se conecta a tus canales. Esta es la receta con la que Truobox arma su VPS de OpenClaw en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con OpenClaw en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=openclaw-es) eliges **OpenClaw** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **2 GB de RAM** y **15 GB** libres en disco.
- Un dominio o subdominio con un registro A hacia la IP del VPS. Si todavía no tienes uno, se usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80, 443 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- openclaw
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Con el dominio de antemano, sin preguntas:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es DOMAIN=openclaw.tudominio.com bash -s -- openclaw
```

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh openclaw
```

## Qué instala

- Docker y Docker Compose (si no están)
- El gateway de OpenClaw (imagen oficial) con un token de acceso propio de tu servidor
- Caddy como proxy con certificado HTTPS automático
- Comandos `openclaw`, `openclaw-setup` (llave de IA) y `openclaw-pair` (vincular tu navegador)

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

https://tu-dominio (con el token del gateway que aparece al entrar por SSH)

Los datos de acceso también aparecen al conectarte por SSH.

## Usar tu propio dominio

Crea un registro A hacia la IP del VPS y corre:

```bash
truobox-domain openclaw.tudominio.com
```

## Actualizar

```
cd /opt/openclaw && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**¿Cómo agrego mi llave de IA?**
Entra por SSH y corre `openclaw-setup`: eliges Anthropic, OpenAI u OpenRouter, pegas la llave y queda configurado el modelo predeterminado del proveedor. La opción «Otro» abre el asistente de OpenClaw para el resto de proveedores y suscripciones.

**El panel dice «pairing required», ¿qué hago?**
Es normal la primera vez que entras desde un navegador nuevo. Deja el panel abierto y corre `openclaw-pair` por SSH para aprobarlo.

**¿Dónde está el token del gateway?**
En `/opt/openclaw/.env` (`GATEWAY_TOKEN`) y en el mensaje que ves al entrar por SSH. Es único para tu servidor y se conserva aunque vuelvas a correr el instalador.

**¿Puedo usar los comandos de OpenClaw?**
Sí. `openclaw <comando>` corre la CLI dentro del contenedor con tu token, por ejemplo `openclaw status`, `openclaw channels add` u `openclaw tui`.

**¿Qué pasa al actualizar?**
Al arrancar la imagen nueva, OpenClaw revisa y migra sus datos solo. Tu configuración, la llave de IA y el token se conservan en los volúmenes de Docker.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala OpenClaw y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de OpenClaw: https://docs.openclaw.ai/install/docker

Otras apps: [n8n](../n8n/README.es.md) · [Coolify](../coolify/README.es.md) · [WordPress](../wordpress/README.es.md) · [Supabase](../supabase/README.es.md) · [Portainer](../portainer/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [CyberPanel](../cyberpanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar OpenClaw en VPS · OpenClaw self hosted · OpenClaw docker · asistente IA self hosted</sub>
