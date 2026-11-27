# Instalar n8n en un VPS con un comando

Instalador para poner **n8n**, automatización de flujos de trabajo (alternativa self-hosted a Zapier y Make), en un VPS con Ubuntu o Debian, con certificado HTTPS automático. Está basado en la receta con la que Truobox instala n8n en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **1 GB de RAM** y **10 GB de disco** libres.
- Un dominio o subdominio apuntando a la IP del VPS (registro A). Si todavía no tienes uno, el instalador usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80 y 443 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/n8n/install.sh | sudo bash
```

Para no responder preguntas, pasa el dominio de antemano:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/n8n/install.sh | sudo DOMAIN=n8n.tudominio.com bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/n8n/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Docker y Docker Compose (si no están)
- n8n con su clave de cifrado propia
- Caddy como proxy con certificado HTTPS automático

Todo queda en `/opt/n8n`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/n8n/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

El [`docker-compose.yml`](docker-compose.yml) que se usa está en esta carpeta.

## Acceso

https://tu-dominio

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

## n8n ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=n8n) eliges n8n al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=n8n).

---

Documentación oficial de n8n: https://docs.n8n.io/hosting/

Otros instaladores: [Coolify](../coolify/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [Supabase](../supabase/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [OpenClaw](../openclaw/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar n8n en VPS · n8n self hosted · n8n docker compose · n8n con HTTPS</sub>
