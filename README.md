<p align="center"><img src="assets/truobox-logo.svg" alt="Truobox" width="320"></p>

# Instaladores de apps para VPS: n8n, Coolify, WordPress, Supabase, Portainer y más

Instala apps self-hosted en tu VPS con **un solo comando**: Docker, contraseñas generadas al azar y **HTTPS automático** con Caddy. Están basadas en las recetas de las apps de un clic de [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-intro) y sirven para cualquier VPS con Ubuntu o Debian.

## Apps

| App | Qué es | RAM mínima | Comando |
|---|---|---|---|
| [n8n](apps/n8n/) | automatización de flujos de trabajo (alternativa self-hosted a Zapier y Make) | 1 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/n8n/install.sh \| sudo bash` |
| [Coolify](apps/coolify/) | plataforma para desplegar apps, bases de datos y servicios desde Git (alternativa self-hosted a Heroku, Vercel y Netlify) | 2 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/coolify/install.sh \| sudo bash` |
| [WordPress](apps/wordpress/) | el gestor de contenidos más usado del mundo | 1 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/wordpress/install.sh \| sudo bash` |
| [Portainer](apps/portainer/) | panel web para administrar contenedores, imágenes, volúmenes y redes de Docker | 512 MB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/portainer/install.sh \| sudo bash` |
| [Supabase](apps/supabase/) | backend completo sobre PostgreSQL: base de datos, autenticación, almacenamiento, API y tiempo real (alternativa open source a Firebase) | 4 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/supabase/install.sh \| sudo bash` |
| [EasyPanel](apps/easypanel/) | panel para desplegar apps en Docker con plantillas de un clic | 2 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/easypanel/install.sh \| sudo bash` |
| [CyberPanel](apps/cyberpanel/) | panel de hosting gratuito con OpenLiteSpeed para sitios, correo, DNS y bases de datos | 2 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/cyberpanel/install.sh \| sudo bash` |
| [OpenClaw](apps/openclaw/) | asistente de IA personal que corre en tu propio servidor y se conecta a tus canales | 2 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/openclaw/install.sh \| sudo bash` |
| [Servidor de Minecraft](apps/minecraft/) | servidor de Minecraft Java Edition (Vanilla, Paper, Fabric o Forge) | 2 GB | `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/apps/minecraft/install.sh \| sudo bash` |

Cada carpeta tiene su guía con requisitos, qué instala, cómo actualizar y preguntas frecuentes.

## Cómo funcionan

- **Un archivo por app**, sin dependencias: se puede leer entero antes de correrlo.
- **Docker oficial**: si no está instalado, se instala con `get.docker.com`.
- **HTTPS sin configurar nada**: Caddy pide el certificado de Let's Encrypt. Sin dominio propio, se usa `<tu-ip>.sslip.io`.
- **Secretos propios**: cada instalación genera sus contraseñas y claves; ninguna viene de ejemplo. Quedan en `/opt/<app>/.env`, con permisos solo para root.
- **Se puede correr de nuevo**: repetir el instalador no cambia las claves ni borra datos.
- **Sin preguntas**: pasa las respuestas como variables (`DOMAIN=…`) y agrega `NONINTERACTIVE=1` para usarlo en scripts o cloud-init.

## ¿Prefieres no administrar el servidor?

En Truobox eliges la app al crear el VPS y queda instalada: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver apps](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-cta) · [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-cta).

¿Cómo rinde el VPS? Mira los [benchmarks públicos](https://github.com/truobox/vps-benchmarks).

## Contribuir

Los instaladores se generan desde `src/` con `node scripts/build.mjs`: edita `src/common.sh`, `src/apps.json` o `src/apps/<app>/`, nunca `apps/` directamente. Si un instalador falla, [abre un issue](../../issues) con tu sistema operativo y la salida.

## Licencia

[MIT](LICENSE). Cada app instalada tiene su propia licencia.
