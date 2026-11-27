# Instalar Servidor de Minecraft en un VPS con un comando

Instalador para poner **Servidor de Minecraft**, servidor de Minecraft Java Edition (Vanilla, Paper, Fabric o Forge), en un VPS con Ubuntu o Debian. Está basado en la receta con la que Truobox instala Servidor de Minecraft en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **2 GB de RAM** y **10 GB de disco** libres.
- Puertos 25565 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/minecraft/install.sh | sudo bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/minecraft/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Docker y Docker Compose (si no están)
- Servidor de Minecraft con la imagen itzg/minecraft-server, con RCON activado
- Memoria de Java ajustada a la RAM del VPS

Todo queda en `/opt/minecraft`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/minecraft/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

El [`docker-compose.yml`](docker-compose.yml) que se usa está en esta carpeta.

## Acceso

IP-del-VPS:25565 desde Minecraft (Multijugador > Agregar servidor)

## Actualizar

```
cd /opt/minecraft && docker compose pull && docker compose up -d (con VERSION=LATEST toma la última versión)
```

## Preguntas frecuentes

**¿Cuánta RAM necesita?**
2 GB para pocos jugadores en Vanilla o Paper; 4 a 8 GB con mods (Forge, Fabric) o más de 10 jugadores.

**¿Paper o Vanilla?**
Paper rinde mejor y acepta plugins; Vanilla es el servidor oficial sin cambios. El instalador propone Paper.

**¿Funciona con Bedrock (celular y consolas)?**
Este instalador es para Java Edition. Para Bedrock existe la imagen itzg/minecraft-bedrock-server.

## Servidor de Minecraft ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=minecraft) eliges Servidor de Minecraft al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=minecraft).

---

Documentación oficial de Servidor de Minecraft: https://docker-minecraft-server.readthedocs.io/

Otros instaladores: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [Supabase](../supabase/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [OpenClaw](../openclaw/)

<sub>crear servidor de Minecraft en VPS · servidor Minecraft Paper VPS · Minecraft server docker · hosting Minecraft</sub>
