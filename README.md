<p align="center"><img src="assets/truobox-logo.svg" alt="Truobox" width="320"></p>

<p align="center">
  <a href="LICENSE"><img alt="Licencia MIT" src="https://img.shields.io/badge/licencia-MIT-blue"></a>
  <a href="../../actions/workflows/lint.yml"><img alt="Lint" src="https://github.com/truobox/vps-apps/actions/workflows/lint.yml/badge.svg"></a>
</p>

# Apps de un clic para VPS: n8n, Coolify, WordPress, Supabase y más

Las recetas con las que [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-intro) arma sus **VPS con apps en un clic**, abiertas para que las uses en cualquier VPS con Ubuntu o Debian. Cada app se instala con Docker o con su instalador oficial, con **HTTPS automático** y **contraseñas generadas en cada servidor**.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- n8n
```

## Apps

| App | Qué es | RAM mínima | Instalar |
|---|---|---|---|
| [n8n](apps/n8n/) | automatización de flujos de trabajo (alternativa self-hosted a Zapier y Make) | 1 GB | `... \| sudo bash -s -- n8n` |
| [Coolify](apps/coolify/) | plataforma para desplegar apps, bases de datos y servicios desde Git (alternativa self-hosted a Heroku, Vercel y Netlify) | 2 GB | `... \| sudo bash -s -- coolify` |
| [WordPress](apps/wordpress/) | el gestor de contenidos más usado del mundo | 1 GB | `... \| sudo bash -s -- wordpress` |
| [Supabase](apps/supabase/) | backend completo sobre PostgreSQL: base de datos, autenticación, almacenamiento, API y tiempo real (alternativa open source a Firebase) | 4 GB | `... \| sudo bash -s -- supabase` |
| [Portainer](apps/portainer/) | panel web para administrar contenedores, imágenes, volúmenes y redes de Docker | 512 MB | `... \| sudo bash -s -- portainer` |
| [OpenClaw](apps/openclaw/) | asistente de IA personal que corre en tu propio servidor y se conecta a tus canales | 2 GB | `... \| sudo bash -s -- openclaw` |
| [EasyPanel](apps/easypanel/) | panel para desplegar apps en Docker con plantillas de un clic | 2 GB | `... \| sudo bash -s -- easypanel` |
| [CyberPanel](apps/cyberpanel/) | panel de hosting gratuito con OpenLiteSpeed para sitios, correo, DNS y bases de datos | 2 GB | `... \| sudo bash -s -- cyberpanel` |
| [Servidor de Minecraft](apps/minecraft/) | servidor de Minecraft Java Edition (Vanilla, Paper, Fabric o Forge) | 2 GB | `... \| sudo bash -s -- minecraft` |

El comando completo es `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- <app>`. Cada carpeta tiene su guía: requisitos, qué instala, cómo acceder, actualizar y preguntas frecuentes.

## Cómo funciona

Cada app sigue el mismo modelo que usan los marketplaces de los grandes proveedores cloud:

1. **Imagen**: con [Packer](packer/proxmox.pkr.hcl) se arma una plantilla con la app instalada y sus imágenes descargadas, pero **sin ninguna clave**.
2. **Primer arranque**: cuando un VPS nuevo arranca desde esa plantilla, `001_onboot` genera sus contraseñas y claves, configura el dominio (`<tu-ip>.sslip.io` hasta que pongas el tuyo) y levanta la app. Mientras tanto el acceso por SSH espera, para que nadie entre a un servidor a medio configurar.
3. **Bienvenida**: al entrar por SSH, el mensaje del día muestra cómo acceder y administrar la app.

[`install.sh`](install.sh) hace los mismos pasos, en el mismo orden, sobre un VPS que ya tienes: lo que se prueba con el instalador es lo que va en la imagen.

Detalles para quien quiera agregar una app o armar sus propias imágenes: [DEVELOPER-GUIDE.md](DEVELOPER-GUIDE.md).

## ¿Prefieres no administrar el servidor?

En Truobox eliges la app al crear el VPS y queda lista en minutos: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver apps](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-cta) · [Ver planes VPS](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-cta).

¿Cómo rinde el VPS? Mira los [benchmarks públicos](https://github.com/truobox/vps-benchmarks).

## Créditos y licencia

Estructura y partes de las recetas adaptadas de [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks) (MIT); detalle en [NOTICE.md](NOTICE.md). Este repositorio se publica bajo [MIT](LICENSE). Cada app instalada tiene su propia licencia.
