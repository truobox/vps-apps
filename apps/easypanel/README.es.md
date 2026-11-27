[English](README.md) · **Español**

# Cómo instalar EasyPanel en un VPS (Docker, HTTPS, un comando)

**EasyPanel**: panel para desplegar apps en Docker con plantillas de un clic. Esta es la receta con la que Truobox arma su VPS de EasyPanel en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con EasyPanel en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=easypanel-es) eliges **EasyPanel** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **2 GB de RAM** y **20 GB** libres en disco.
- Puertos 80, 443, 3000 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- easypanel
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh easypanel
```

## Qué instala

- Docker (si no está)
- EasyPanel con su contenedor oficial de instalación, que activa Docker Swarm y trae su propio proxy (Traefik) con certificados HTTPS

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

http://IP-del-VPS:3000 (después le asignas un dominio con HTTPS desde Settings)

Los datos de acceso también aparecen al conectarte por SSH.

## Actualizar

```
Desde el propio panel de EasyPanel, en Settings.
```

## Preguntas frecuentes

**¿Necesito un VPS limpio?**
Sí: EasyPanel necesita los puertos 80 y 443 libres. El instalador se detiene si ya están en uso.

**¿Quién es el administrador?**
La primera cuenta que se crea en http://IP-del-VPS:3000. Entra y créala apenas el servidor esté listo.

**¿Cómo uso mi dominio?**
Crea un registro A hacia el VPS y asígnalo al panel en Settings; EasyPanel emite el certificado HTTPS. Cada app que despliegues puede tener su propio dominio.

**¿Puedo cerrar el puerto 3000 con ufw?**
No sirve: Docker publica el puerto por fuera de ufw. Con el dominio del panel funcionando, entra siempre por HTTPS.

**¿Es gratis?**
EasyPanel tiene un plan gratuito con límites y planes pagos; revisa las condiciones en su sitio.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala EasyPanel y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de EasyPanel: https://easypanel.io/docs

Otras apps: [n8n](../n8n/README.es.md) · [Coolify](../coolify/README.es.md) · [WordPress](../wordpress/README.es.md) · [Supabase](../supabase/README.es.md) · [Portainer](../portainer/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [CyberPanel](../cyberpanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar EasyPanel en VPS · EasyPanel Ubuntu · panel Docker para VPS</sub>
