[English](README.md) · **Español**

# Cómo instalar Servidor de Minecraft en un VPS (Docker, HTTPS, un comando)

**Servidor de Minecraft**: servidor de Minecraft Java Edition (Vanilla, Paper, Fabric o Forge). Esta es la receta con la que Truobox arma su VPS de Servidor de Minecraft en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con Servidor de Minecraft en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=minecraft-es) eliges **Servidor de Minecraft** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **2 GB de RAM** y **10 GB** libres en disco.
- Puertos 25565 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- minecraft
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh minecraft
```

## Qué instala

- Docker y Docker Compose (si no están)
- Servidor de Minecraft Java Edition (Paper por defecto) con la imagen itzg/minecraft-server
- Memoria de Java ajustada a la RAM de tu VPS y parámetros de rendimiento recomendados
- Consola RCON con su contraseña propia, sin exponer el puerto a internet
- El mundo guardado en /opt/minecraft/data, fácil de respaldar

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

IP-de-tu-VPS:25565 desde Minecraft Java Edition (Multijugador > Agregar servidor)

Los datos de acceso también aparecen al conectarte por SSH.

## Actualizar

```
cd /opt/minecraft && docker compose pull && docker compose up -d (con MC_VERSION=LATEST toma la última versión de Minecraft)
```

## Preguntas frecuentes

**¿Cuánta RAM necesita?**
2 GB para pocos jugadores en Vanilla o Paper; 4 a 8 GB con mods (Forge, Fabric) o más de 10 jugadores. El instalador le da a Java cerca del 75 % de la RAM del VPS; lo cambias con MEMORY en /opt/minecraft/.env.

**¿Paper o Vanilla?**
Paper rinde mejor y acepta plugins; Vanilla es el servidor oficial sin cambios. El instalador usa Paper; para cambiar, pon SERVER_TYPE=VANILLA (o FABRIC, FORGE) en /opt/minecraft/.env y corre docker compose up -d.

**¿Cómo cambio de versión de Minecraft?**
Pon la versión en MC_VERSION dentro de /opt/minecraft/.env (por ejemplo 1.21.4, o LATEST) y corre `cd /opt/minecraft && docker compose up -d`. Haz un respaldo antes: un mundo abierto en una versión nueva ya no abre en una anterior.

**¿Por qué se pierden mis cambios en server.properties?**
Nombre, jugadores, modo de juego, dificultad y memoria se toman de /opt/minecraft/.env en cada arranque. Cámbialos ahí; el resto de server.properties en /opt/minecraft/data sí se respeta.

**¿Cómo respaldo el mundo?**
Detén el servidor y comprime la carpeta data: `cd /opt/minecraft && docker compose stop && tar czf /root/minecraft-$(date +%F).tar.gz data && docker compose start`.

**¿Funciona con Bedrock (celular y consolas)?**
Este instalador es para Java Edition. Para Bedrock existe la imagen itzg/minecraft-bedrock-server.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala Servidor de Minecraft y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de Servidor de Minecraft: https://docker-minecraft-server.readthedocs.io/

Otras apps: [n8n](../n8n/README.es.md) · [Coolify](../coolify/README.es.md) · [WordPress](../wordpress/README.es.md) · [Supabase](../supabase/README.es.md) · [Portainer](../portainer/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [CyberPanel](../cyberpanel/README.es.md)

<sub>crear servidor de Minecraft en VPS · servidor Minecraft Paper VPS · Minecraft server docker · hosting Minecraft</sub>
