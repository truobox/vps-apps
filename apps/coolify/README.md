# Instalar Coolify en un VPS con un comando

Instalador para poner **Coolify**, plataforma para desplegar apps, bases de datos y servicios desde Git (alternativa self-hosted a Heroku, Vercel y Netlify), en un VPS con Ubuntu o Debian. Está basado en la receta con la que Truobox instala Coolify en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **2 GB de RAM** y **30 GB de disco** libres.
- Puertos 80, 443, 8000, 6001 y 6002 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/coolify/install.sh | sudo bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/coolify/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Coolify con su instalador oficial (incluye Docker, su proxy y certificados)

Todo queda en `/opt/coolify`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/coolify/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

## Acceso

http://IP-del-VPS:8000 (después le asignas un dominio con HTTPS desde Settings)

## Actualizar

```
Desde el propio panel de Coolify (Settings > Update).
```

## Preguntas frecuentes

**¿Coolify o EasyPanel?**
Los dos despliegan apps en Docker con interfaz web. Coolify es open source completo y tiene más integraciones con Git; EasyPanel es más simple de entrar.

**¿Necesito un VPS limpio?**
Sí: Coolify usa los puertos 80 y 443 para su proxy. Instálalo en un VPS sin otro servidor web.

**¿Qué es el ajuste del instalador?**
Desde Coolify 4.6.0 el instalador oficial puede elegir una versión de imagen auxiliar que no existe. El script la fija en `latest`; si el instalador ya viene corregido, el ajuste no hace nada.

## Coolify ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=coolify) eliges Coolify al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=coolify).

---

Documentación oficial de Coolify: https://coolify.io/docs/

Otros instaladores: [n8n](../n8n/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [Supabase](../supabase/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [OpenClaw](../openclaw/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar Coolify en VPS · Coolify self hosted · alternativa a Vercel self hosted · Coolify Ubuntu</sub>
