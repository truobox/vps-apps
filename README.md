<p align="center"><img src="assets/truobox-logo.svg" alt="Truobox" width="320"></p>

<p align="center">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-blue"></a>
  <a href="../../actions/workflows/lint.yml"><img alt="Lint" src="https://github.com/truobox/vps-apps/actions/workflows/lint.yml/badge.svg"></a>
</p>

<p align="center"><b>English</b> · <a href="README.es.md">Español</a></p>

# One-click VPS apps: install n8n, Coolify, WordPress, Supabase and more on any VPS

The recipes [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-intro) uses to build its **one-click app VPS**, open for you to use on any Ubuntu or Debian VPS. Each app is installed with Docker or its official installer, with **automatic HTTPS** and **passwords generated on each server**.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- n8n
```

## Apps

| App | What it is | Min. RAM | Install |
|---|---|---|---|
| [n8n](apps/n8n/) | workflow automation (a self-hosted alternative to Zapier and Make) | 1 GB | `... \| sudo bash -s -- n8n` |
| [Coolify](apps/coolify/) | a platform to deploy apps, databases and services from Git (a self-hosted alternative to Heroku, Vercel and Netlify) | 2 GB | `... \| sudo bash -s -- coolify` |
| [WordPress](apps/wordpress/) | the world's most popular content management system | 1 GB | `... \| sudo bash -s -- wordpress` |
| [Supabase](apps/supabase/) | a complete backend on PostgreSQL: database, authentication, storage, APIs and realtime (an open source alternative to Firebase) | 4 GB | `... \| sudo bash -s -- supabase` |
| [Portainer](apps/portainer/) | a web UI to manage Docker containers, images, volumes and networks | 512 MB | `... \| sudo bash -s -- portainer` |
| [OpenClaw](apps/openclaw/) | a personal AI assistant that runs on your own server and connects to your channels | 2 GB | `... \| sudo bash -s -- openclaw` |
| [EasyPanel](apps/easypanel/) | a server control panel to deploy Docker apps with one-click templates | 2 GB | `... \| sudo bash -s -- easypanel` |
| [CyberPanel](apps/cyberpanel/) | a free hosting control panel with OpenLiteSpeed for websites, email, DNS and databases | 2 GB | `... \| sudo bash -s -- cyberpanel` |
| [Minecraft Server](apps/minecraft/) | a Minecraft Java Edition server (Vanilla, Paper, Fabric or Forge) | 2 GB | `... \| sudo bash -s -- minecraft` |

The full command is `curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- <app>`. Each folder has its guide: requirements, what it installs, access, updates and FAQ. Add `TRUOBOX_LANG=es` after `sudo` for server messages in Spanish.

## How it works

1. **Image**: [Packer](packer/proxmox.pkr.hcl) builds a template with the app installed and its images downloaded, but **without any secrets**.
2. **First boot**: when a new VPS boots from that template, `001_onboot` generates its passwords and keys, sets the domain (`<your-ip>.sslip.io` until you set yours) and starts the app. Until then SSH waits, so nobody lands on a half-configured server.
3. **Welcome**: when you log in over SSH, the message of the day shows how to access and manage the app.

[`install.sh`](install.sh) runs the same steps, in the same order, on a VPS you already have: what's tested with the installer is what goes into the image.

Details for adding an app or building your own images: [DEVELOPER-GUIDE.md](DEVELOPER-GUIDE.md).

## Rather not manage the server?

At Truobox you pick the app when you create the VPS and it's ready in minutes: KVM VPS with NVMe disk, dedicated IPv4, unmetered traffic and support. [See apps](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-cta) · [See VPS plans](https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=readme-cta).

How does the VPS perform? See the [public benchmarks](https://github.com/truobox/vps-benchmarks).

## Credits and license

Structure and parts of the recipes adapted from [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks) (MIT); details in [NOTICE.md](NOTICE.md). This repository is released under the [MIT](LICENSE) license. Each installed app has its own license.

<sub>one-click apps · VPS apps · self-hosted · docker compose · install n8n on VPS · install Coolify · WordPress Docker · Supabase self-hosted · Portainer · Minecraft server VPS</sub>
