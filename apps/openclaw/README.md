# Instalar OpenClaw en un VPS con un comando

Instalador para poner **OpenClaw**, asistente de IA personal que corre en tu propio servidor y se conecta a tus canales, en un VPS con Ubuntu o Debian, con certificado HTTPS automático. Está basado en la receta con la que Truobox instala OpenClaw en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **2 GB de RAM** y **15 GB de disco** libres.
- Un dominio o subdominio apuntando a la IP del VPS (registro A). Si todavía no tienes uno, el instalador usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80 y 443 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/openclaw/install.sh | sudo bash
```

Para no responder preguntas, pasa el dominio de antemano:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/openclaw/install.sh | sudo DOMAIN=openclaw.tudominio.com bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/openclaw/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Docker y Docker Compose (si no están)
- El gateway de OpenClaw con un token de acceso generado
- Caddy como proxy con certificado HTTPS automático

Todo queda en `/opt/openclaw`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/openclaw/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

El [`docker-compose.yml`](docker-compose.yml) que se usa está en esta carpeta.

## Acceso

https://tu-dominio

## Actualizar

```
cd /opt/openclaw && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**¿Necesito una llave de IA?**
Sí. OpenClaw usa el modelo que elijas; la llave de tu proveedor de IA se agrega desde su panel.

**¿Por qué monta el socket de Docker?**
OpenClaw lo usa para ejecutar herramientas en contenedores. Es acceso total a Docker en ese VPS: úsalo en un servidor dedicado a OpenClaw.

## OpenClaw ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=openclaw) eliges OpenClaw al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=openclaw).

---

Documentación oficial de OpenClaw: https://openclaw.ai/

Otros instaladores: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [Supabase](../supabase/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar OpenClaw en VPS · OpenClaw self hosted · OpenClaw docker · asistente IA self hosted</sub>
