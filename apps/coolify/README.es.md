[English](README.md) · **Español**

# Cómo instalar Coolify en un VPS (Docker, HTTPS, un comando)

**Coolify**: plataforma para desplegar apps, bases de datos y servicios desde Git (alternativa self-hosted a Heroku, Vercel y Netlify). Esta es la receta con la que Truobox arma su VPS de Coolify en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con Coolify en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=coolify-es) eliges **Coolify** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **2 GB de RAM** y **30 GB** libres en disco.
- Puertos 80, 443 (TCP, UDP), 8000, 6001, 6002 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- coolify
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh coolify
```

## Qué instala

- Docker y Docker Compose (si no están)
- Coolify con su instalador oficial, con secretos y llave SSH propios de tu servidor
- Una cuenta de administrador ya creada, para que nadie tome la página de registro antes que tú
- El acceso SSH de Coolify a este mismo servidor, listo para desplegar aquí

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

http://IP-del-VPS:8000 (usuario y contraseña en /root/coolify-admin.txt; después le asignas un dominio con HTTPS desde Settings)

Los datos de acceso también aparecen al conectarte por SSH.

## Actualizar

```
Desde el panel de Coolify (Settings > Update) o con `truobox-coolify update`.
```

## Preguntas frecuentes

**¿Coolify o EasyPanel?**
Los dos despliegan apps en Docker con interfaz web. Coolify es open source completo y tiene más integraciones con Git; EasyPanel es más simple de entrar.

**¿Necesito un VPS limpio?**
Sí: Coolify usa los puertos 80 y 443 para su proxy. Instálalo en un VPS sin otro servidor web.

**¿Dónde están el usuario y la contraseña?**
En `/root/coolify-admin.txt`. La cuenta se crea al instalar, así la página de registro nunca queda abierta. Cambia el correo y la contraseña en tu perfil al entrar.

**Coolify dice que este servidor no está disponible**
Corre `truobox-coolify repair-ssh`: vuelve a autorizar la llave con la que Coolify entra como root, usa el puerto SSH real del servidor y prueba la conexión.

**¿Qué es el ajuste del instalador?**
Desde Coolify 4.6.0 el instalador oficial puede elegir una versión de imagen auxiliar que no existe. El script la fija en `latest`; si el instalador ya viene corregido, el ajuste no hace nada.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala Coolify y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de Coolify: https://coolify.io/docs/

Otras apps: [n8n](../n8n/README.es.md) · [WordPress](../wordpress/README.es.md) · [Supabase](../supabase/README.es.md) · [Portainer](../portainer/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [CyberPanel](../cyberpanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar Coolify en VPS · Coolify self hosted · alternativa a Vercel self hosted · Coolify Ubuntu</sub>
