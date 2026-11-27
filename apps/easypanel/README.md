# Instalar EasyPanel en un VPS con un comando

Instalador para poner **EasyPanel**, panel para desplegar apps en Docker con plantillas de un clic, en un VPS con Ubuntu o Debian. Está basado en la receta con la que Truobox instala EasyPanel en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **2 GB de RAM** y **20 GB de disco** libres.
- Puertos 80, 443 y 3000 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/easypanel/install.sh | sudo bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/easypanel/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Docker (si no está)
- EasyPanel con su contenedor oficial de instalación (trae su propio proxy y certificados)

Todo queda en `/opt/easypanel`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/easypanel/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

## Acceso

http://IP-del-VPS:3000 (después le asignas un dominio con HTTPS desde Settings)

## Actualizar

```
Desde el propio panel de EasyPanel.
```

## Preguntas frecuentes

**¿Necesito un VPS limpio?**
Sí: EasyPanel necesita los puertos 80 y 443 libres. El instalador se detiene si ya están en uso.

**¿Es gratis?**
EasyPanel tiene un plan gratuito con límites y planes pagos; revisa las condiciones en su sitio.

## EasyPanel ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=easypanel) eliges EasyPanel al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=easypanel).

---

Documentación oficial de EasyPanel: https://easypanel.io/docs

Otros instaladores: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [Supabase](../supabase/) · [CyberPanel](../cyberpanel/) · [OpenClaw](../openclaw/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar EasyPanel en VPS · EasyPanel Ubuntu · panel Docker para VPS</sub>
