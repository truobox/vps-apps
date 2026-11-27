[English](README.md) · **Español**

# Cómo instalar WordPress en un VPS (Docker, HTTPS, un comando)

**WordPress**: el gestor de contenidos más usado del mundo. Esta es la receta con la que Truobox arma su VPS de WordPress en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con WordPress en un clic

Al crear tu VPS en [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=wordpress-es) eliges **WordPress** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- Ubuntu 24.04 (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.
- Al menos **1 GB de RAM** y **20 GB** libres en disco.
- Un dominio o subdominio con un registro A hacia la IP del VPS. Si todavía no tienes uno, se usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.
- Puertos 80, 443 abiertos.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es bash -s -- wordpress
```

`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.

Con el dominio de antemano, sin preguntas:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo TRUOBOX_LANG=es DOMAIN=wordpress.tudominio.com bash -s -- wordpress
```

Si prefieres revisar el script antes de correrlo (es buena práctica):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo TRUOBOX_LANG=es bash install.sh wordpress
```

## Qué instala

- Docker y Docker Compose (si no están)
- WordPress oficial (Apache + PHP) con MariaDB 11.4 LTS y claves de base de datos propias de tu servidor
- Caddy como proxy con certificado HTTPS automático
- WP-CLI listo para usar y protecciones básicas: sin PHP en uploads, XML-RPC cerrado y editor de archivos desactivado

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

https://tu-dominio

Los datos de acceso también aparecen al conectarte por SSH.

## Usar tu propio dominio

Crea un registro A hacia la IP del VPS y corre:

```bash
truobox-domain wordpress.tudominio.com
```

## Actualizar

```
WordPress, temas y plugins se actualizan desde el escritorio de WordPress (las actualizaciones menores de seguridad son automáticas). PHP, servidor web y base de datos: cd /opt/wordpress && docker compose pull && docker compose up -d
```

## Preguntas frecuentes

**¿Sirve para WooCommerce?**
Sí. Para una tienda con tráfico conviene 2 GB de RAM o más y agregar un plugin de caché.

**¿Dónde están mis archivos?**
En `/opt/wordpress/html` (temas, plugins y uploads en `wp-content`), accesibles por SFTP con tu usuario del servidor. La base de datos vive en el volumen `wordpress_db_data`; para un respaldo: `cd /opt/wordpress && docker compose exec -T db sh -c 'mariadb-dump -uwordpress -p"$MARIADB_PASSWORD" wordpress' > respaldo.sql`.

**¿Cómo cambio el dominio?**
Crea un registro A hacia el servidor y corre `truobox-domain www.tudominio.com`: el certificado y la dirección de WordPress cambian solos. Para corregir enlaces viejos dentro de tus entradas: `cd /opt/wordpress && docker compose run --rm cli wp search-replace https://dominio-viejo https://www.tudominio.com`.

**¿Por qué no funciona Jetpack o la app móvil de WordPress?**
Necesitan XML-RPC, que viene cerrado porque es el blanco favorito de los ataques de contraseñas. Para abrirlo, borra el bloque `xmlrpc.php` de `/opt/wordpress/config/apache-hardening.conf` y corre `cd /opt/wordpress && docker compose restart wordpress`.

**¿WordPress puede enviar correos?**
El servidor no trae un servidor de correo. Instala un plugin SMTP (por ejemplo WP Mail SMTP) con tu cuenta de correo para que lleguen los avisos y los restablecimientos de contraseña.

**¿Qué pasa si pierdo el archivo .env?**
Guarda una copia de `/opt/wordpress/.env`: MariaDB solo toma esas claves al crear la base, así que sin ellas WordPress no puede conectarse.

**¿Y si prefiero no administrar el servidor?**
En Truobox hay hosting WordPress administrado, con respaldos y actualizaciones incluidos.

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [`scripts/`](scripts/) | Se corre al armar la imagen: instala WordPress y descarga lo necesario. Sin claves. |
| [`files/`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de WordPress: https://hub.docker.com/_/wordpress

Otras apps: [n8n](../n8n/README.es.md) · [Coolify](../coolify/README.es.md) · [Supabase](../supabase/README.es.md) · [Portainer](../portainer/README.es.md) · [OpenClaw](../openclaw/README.es.md) · [EasyPanel](../easypanel/README.es.md) · [CyberPanel](../cyberpanel/README.es.md) · [Servidor de Minecraft](../minecraft/README.es.md)

<sub>instalar WordPress en VPS · WordPress docker compose · WordPress con HTTPS en VPS · WordPress Ubuntu VPS</sub>
