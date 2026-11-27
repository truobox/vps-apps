[English](README.md) · **Español**

# Cómo instalar CyberPanel en un VPS (Docker, HTTPS, un comando)

**CyberPanel**: panel de hosting gratuito con OpenLiteSpeed para sitios, correo, DNS y bases de datos. Esta es la receta con la que Truobox arma su VPS de CyberPanel en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con CyberPanel en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=cyberpanel-es) eliges **CyberPanel** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 20.04, 22.04, 24.04 y 26.04 (x86_64); CyberPanel también soporta AlmaLinux 8, 9 y 10, que este instalador no cubre
- Al menos **2 GB de RAM** y **20 GB** libres en disco.
- Puertos 80, 443, 8090, 7080 (OpenLiteSpeed WebAdmin); SMTP/POP3/IMAP 25, 465, 587, 110, 143, 993, 995; FTP 21, 40110-40210; DNS 53 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- cyberpanel
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh cyberpanel
```

## Qué instala

- CyberPanel con OpenLiteSpeed, MariaDB, Postfix, Dovecot, PowerDNS y Pure-FTPd, con su instalador oficial
- Memcached y Redis con sus extensiones de PHP
- Contraseña de administrador generada al azar en cada servidor, guardada en un archivo que solo lee root
- firewalld como firewall (CyberPanel reemplaza a ufw)

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

https://IP-del-VPS:8090 (usuario admin, contraseña en /etc/cyberpanel/adminPass)

Los datos de acceso también aparecen al conectarte por SSH.

## Actualizar

```
sh <(curl -fsSL https://raw.githubusercontent.com/usmannasir/cyberpanel/stable/preUpgrade.sh)
```

## Preguntas frecuentes

**¿Qué sistema operativo necesito?**
Un VPS limpio con Ubuntu 20.04, 22.04, 24.04 o 26.04 de 64 bits (x86_64). La imagen de Truobox usa Ubuntu 24.04. No lo instales sobre un servidor que ya tenga otro panel, Docker o un servidor web.

**¿Cuánto tarda?**
Entre 10 y 20 minutos: el instalador oficial corre en el primer arranque de tu servidor. Mientras tanto el acceso SSH espera; al entrar, el mensaje de bienvenida te dice si terminó.

**¿Dónde está la contraseña de admin?**
Se genera al azar en cada servidor y queda en `/etc/cyberpanel/adminPass`, que solo puede leer root. Para cambiarla: `adminPass 'tu-nueva-contraseña'`.

**¿Por qué el navegador avisa del certificado?**
El panel en el puerto 8090 usa un certificado autofirmado hasta que le asignas un dominio desde SSL > Hostname SSL.

**¿CyberPanel o cPanel?**
CyberPanel es gratis y usa OpenLiteSpeed; cPanel tiene licencia paga y más ecosistema. Para pocos sitios propios, CyberPanel alcanza.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala CyberPanel y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de CyberPanel: https://cyberpanel.net/KnowledgeBase/

Otras apps: [n8n](../n8n/README.es.md) · [Coolify](../coolify/README.es.md) · [WordPress](../wordpress/README.es.md) · [Supabase](../supabase/README.es.md) · [Portainer](../portainer/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar CyberPanel en VPS · CyberPanel OpenLiteSpeed · panel de hosting gratis VPS · alternativa a cPanel gratis</sub>
