[English](README.md) · **Español**

# Cómo instalar n8n en un VPS (Docker, HTTPS, un comando)

**n8n**: automatización de flujos de trabajo (alternativa self-hosted a Zapier y Make). Esta es la receta con la que Truobox arma su VPS de n8n en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con n8n en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=n8n-es) eliges **n8n** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **1 GB de RAM** y **10 GB** libres en disco.
- Un dominio o subdominio con un registro A hacia la IP del VPS. Si todavía no tienes uno, se usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80, 443 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- n8n
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Con el dominio de antemano, sin preguntas:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es DOMAIN=n8n.tudominio.com bash -s -- n8n
```

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh n8n
```

## Qué instala

- Docker y Docker Compose (si no están)
- n8n con su clave de cifrado propia
- Caddy como proxy con certificado HTTPS automático

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

https://tu-dominio

Los datos de acceso también aparecen al conectarte por SSH.

## Usar tu propio dominio

Crea un registro A hacia la IP del VPS y corre:

```bash
truobox-domain n8n.tudominio.com
```

## Actualizar

```
cd /opt/n8n && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**¿Funcionan los webhooks?**
Sí. El instalador configura `WEBHOOK_URL` con tu dominio en HTTPS, que es lo que piden Telegram, WhatsApp, Stripe y la mayoría de los servicios.

**¿Cuánta RAM necesita n8n?**
Con 1 GB arranca; para flujos con muchos datos o ejecuciones en paralelo conviene 2 a 4 GB.

**¿Qué pasa si pierdo el archivo .env?**
Guarda una copia de `/opt/n8n/.env`: sin `N8N_ENCRYPTION_KEY` no se pueden leer las credenciales que n8n guardó.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala n8n y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de n8n: https://docs.n8n.io/hosting/

Otras apps: [Coolify](../coolify/README.es.md) · [WordPress](../wordpress/README.es.md) · [Supabase](../supabase/README.es.md) · [Portainer](../portainer/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [CyberPanel](../cyberpanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar n8n en VPS · n8n self hosted · n8n docker compose · n8n con HTTPS</sub>
