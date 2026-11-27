[English](README.md) · **Español**

# Cómo instalar Supabase en un VPS (Docker, HTTPS, un comando)

**Supabase**: backend completo sobre PostgreSQL: base de datos, autenticación, almacenamiento, API y tiempo real (alternativa open source a Firebase). Esta es la receta con la que Truobox arma su VPS de Supabase en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con Supabase en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=supabase-es) eliges **Supabase** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **4 GB de RAM** y **30 GB** libres en disco.
- Un dominio o subdominio con un registro A hacia la IP del VPS. Si todavía no tienes uno, se usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80, 443 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- supabase
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Con el dominio de antemano, sin preguntas:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es DOMAIN=supabase.tudominio.com bash -s -- supabase
```

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh supabase
```

## Qué instala

- Docker y Docker Compose (si no están)
- Supabase self-hosted 0.8.5, la versión oficial para Docker publicada por Supabase
- Claves propias de cada servidor (JWT, ANON_KEY, SERVICE_ROLE_KEY, llaves publicable y secreta, y contraseñas) generadas en el primer arranque con los scripts oficiales
- Caddy como proxy con certificado HTTPS automático; la API y Postgres quedan solo en 127.0.0.1

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

https://tu-dominio (panel Studio y API en la misma dirección; usuario y contraseña en /opt/supabase/.env)

Los datos de acceso también aparecen al conectarte por SSH.

## Usar tu propio dominio

Crea un registro A hacia la IP del VPS y corre:

```bash
truobox-domain supabase.tudominio.com
```

## Actualizar

```
cd /opt/supabase && sh update.sh && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**¿Las claves son seguras?**
Sí. Nunca se usan las claves de ejemplo: cada servidor genera en su primer arranque su JWT_SECRET, ANON_KEY, SERVICE_ROLE_KEY, llaves publicable y secreta y contraseñas con los scripts oficiales de Supabase. Si alguna quedara con el valor de ejemplo, Supabase no se inicia.

**¿Dónde están las llaves para mi app?**
En `/opt/supabase/.env`. En el frontend usa `ANON_KEY` o `SUPABASE_PUBLISHABLE_KEY`. `SERVICE_ROLE_KEY` y `SUPABASE_SECRET_KEY` saltan la seguridad de filas (RLS): úsalas solo en tu servidor y nunca en el frontend ni en una app móvil.

**¿Cómo entro al panel Studio?**
Abre `https://tu-dominio` y usa `DASHBOARD_USERNAME` y `DASHBOARD_PASSWORD` de `/opt/supabase/.env`.

**¿Cómo uso mi propio dominio?**
Crea un registro A hacia el servidor y corre `truobox-domain supabase.tudominio.com`. Cambia el certificado y las URLs de Supabase, que se reinicia durante un minuto. Si `SITE_URL` apunta a tu frontend, ese valor no se toca.

**¿Cómo me conecto a Postgres?**
Por el pooler en los puertos 5432 (sesión) y 6543 (transacción), con el usuario `postgres.<POOLER_TENANT_ID>` y `POSTGRES_PASSWORD` de `/opt/supabase/.env`. Solo escuchan en 127.0.0.1: desde tu PC usa un túnel SSH (`ssh -L 5432:127.0.0.1:5432 root@tu-servidor`). Para abrirlo a internet pon `POOLER_BIND_ADDRESS=0.0.0.0` en el `.env` y corre `docker compose up -d`; Docker publica el puerto aunque el firewall lo bloquee.

**¿Por qué 4 GB de RAM?**
Supabase levanta más de diez contenedores (Postgres, Auth, Storage, Realtime, Studio y otros). Con menos memoria arranca, pero se vuelve inestable.

**¿Cómo actualizo?**
Con el actualizador oficial de Supabase: `cd /opt/supabase && sh update.sh`, que conserva tu `.env` y `docker-compose.override.yml`; después `docker compose pull && docker compose up -d`. Haz un respaldo de la base antes.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala Supabase y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de Supabase: https://supabase.com/docs/guides/self-hosting/docker

Otras apps: [n8n](../n8n/README.es.md) · [Coolify](../coolify/README.es.md) · [WordPress](../wordpress/README.es.md) · [Portainer](../portainer/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [CyberPanel](../cyberpanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar Supabase en VPS · Supabase self hosted · Supabase docker · alternativa a Firebase self hosted</sub>
