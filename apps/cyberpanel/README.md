# Instalar CyberPanel en un VPS con un comando

Instalador para poner **CyberPanel**, panel de hosting gratuito con OpenLiteSpeed para sitios, correo, DNS y bases de datos, en un VPS con Ubuntu o Debian. Está basado en la receta con la que Truobox instala CyberPanel en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **2 GB de RAM** y **20 GB de disco** libres.
- Puertos 80, 443 y 8090, más los de correo, FTP y DNS si los usas abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/cyberpanel/install.sh | sudo bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/cyberpanel/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- CyberPanel con OpenLiteSpeed, Memcached y Redis, con su instalador oficial
- Contraseña de administrador generada al azar

Todo queda en `/opt/cyberpanel`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/cyberpanel/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

## Acceso

https://IP-del-VPS:8090 (usuario admin)

## Actualizar

```
Desde el propio panel o con el script oficial de actualización de CyberPanel.
```

## Preguntas frecuentes

**¿Qué sistema operativo necesito?**
Un VPS limpio con Ubuntu o AlmaLinux en una versión que soporte CyberPanel (revisa su documentación). No lo instales sobre un servidor que ya tenga otro panel o servidor web.

**¿Cuánto tarda?**
Entre 10 y 20 minutos: compila e instala varios servicios.

**¿CyberPanel o cPanel?**
CyberPanel es gratis y usa OpenLiteSpeed; cPanel tiene licencia paga y más ecosistema. Para pocos sitios propios, CyberPanel alcanza.

## CyberPanel ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=cyberpanel) eliges CyberPanel al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=cyberpanel).

---

Documentación oficial de CyberPanel: https://cyberpanel.net/KnowledgeBase/

Otros instaladores: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [Supabase](../supabase/) · [EasyPanel](../easypanel/) · [OpenClaw](../openclaw/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar CyberPanel en VPS · CyberPanel OpenLiteSpeed · panel de hosting gratis VPS · alternativa a cPanel gratis</sub>
