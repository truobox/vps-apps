# Instalar WordPress en un VPS con un comando

Instalador para poner **WordPress**, el gestor de contenidos más usado del mundo, en un VPS con Ubuntu o Debian, con certificado HTTPS automático. Está basado en la receta con la que Truobox instala WordPress en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **1 GB de RAM** y **20 GB de disco** libres.
- Un dominio o subdominio apuntando a la IP del VPS (registro A). Si todavía no tienes uno, el instalador usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80 y 443 abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/wordpress/install.sh | sudo bash
```

Para no responder preguntas, pasa el dominio de antemano:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/wordpress/install.sh | sudo DOMAIN=wordpress.tudominio.com bash
```

Si prefieres revisarlo antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/wordpress/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

## Qué instala

- Docker y Docker Compose (si no están)
- WordPress oficial con MariaDB 11 y contraseñas generadas
- Caddy como proxy con certificado HTTPS automático

Todo queda en `/opt/wordpress`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en `/opt/wordpress/.env` (solo las puede leer root). Correr el instalador de nuevo no las cambia.

El [`docker-compose.yml`](docker-compose.yml) que se usa está en esta carpeta.

## Acceso

https://tu-dominio

## Actualizar

```
WordPress, temas y plugins se actualizan desde el escritorio de WordPress. Para la imagen: cd /opt/wordpress && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**¿Sirve para WooCommerce?**
Sí. Para una tienda con tráfico conviene 2 GB de RAM o más y agregar una caché.

**¿Dónde están mis archivos?**
En el volumen `wordpress_wp_data` de Docker y la base en `wordpress_db_data`. Para respaldar, copia esos volúmenes o exporta con un plugin de respaldo.

**¿Y si prefiero no administrar el servidor?**
En Truobox hay hosting WordPress administrado, con respaldos y actualizaciones incluidos.

## WordPress ya instalado, sin administrar nada

En [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=wordpress) eliges WordPress al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=wordpress).

---

Documentación oficial de WordPress: https://hub.docker.com/_/wordpress

Otros instaladores: [n8n](../n8n/) · [Coolify](../coolify/) · [Portainer](../portainer/) · [Supabase](../supabase/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [OpenClaw](../openclaw/) · [Servidor de Minecraft](../minecraft/)

<sub>instalar WordPress en VPS · WordPress docker compose · WordPress con HTTPS en VPS · WordPress Ubuntu VPS</sub>
