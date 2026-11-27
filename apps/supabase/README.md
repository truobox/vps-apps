# Instalar Supabase en un VPS con un comando

Instalador para poner **Supabase**, backend completo sobre PostgreSQL: base de datos, autenticación, almacenamiento, API y tiempo real (alternativa open source a Firebase), en un VPS con Ubuntu o Debian, con certificado HTTPS automático. Está basado en la receta con la que Truobox instala Supabase en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **4 GB de RAM** y **30 GB de disco** libres.
- Un dominio o subdominio apuntando a la IP del VPS (registro A). Si todavía no tienes uno, el instalador usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80 y 443 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/supabase/install.sh | sudo bash
```

Para no responder preguntas, pasa el dominio de antemano:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/supabase/install.sh | sudo DOMAIN=supabase.tudominio.com bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/supabase/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Docker y Docker Compose (si no están)
- Supabase con la configuración oficial para Docker y claves propias generadas con su script oficial
- Caddy como proxy con certificado HTTPS automático

Todo queda en `/opt/supabase`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/supabase/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

El [`docker-compose.yml`](docker-compose.yml) que se usa está en esta carpeta.

## Acceso

https://tu-dominio (panel Studio y API en la misma dirección)

## Actualizar

```
cd /opt/supabase/upstream && git pull && cd docker && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**¿Las claves son seguras?**
Sí. El instalador no usa las claves de ejemplo: genera JWT, ANON_KEY, SERVICE_ROLE_KEY y contraseñas nuevas con el script oficial de Supabase.

**¿Por qué 4 GB de RAM?**
Supabase levanta más de diez contenedores (Postgres, Auth, Storage, Realtime, Studio y otros). Con menos memoria arranca, pero se vuelve inestable.

**¿Dónde están las llaves para mi app?**
`ANON_KEY` y `SERVICE_ROLE_KEY` están en `/opt/supabase/upstream/docker/.env`. La `SERVICE_ROLE_KEY` nunca va en el frontend.

## Supabase ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=supabase) eliges Supabase al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=supabase).

---

Documentación oficial de Supabase: https://supabase.com/docs/guides/self-hosting/docker

Otros instaladores: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [OpenClaw](../openclaw/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar Supabase en VPS · Supabase self hosted · Supabase docker · alternativa a Firebase self hosted</sub>
