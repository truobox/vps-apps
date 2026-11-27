**English** · [Español](README.es.md)

# How to install n8n on a VPS (Docker, HTTPS, one command)

**n8n**: workflow automation (a self-hosted alternative to Zapier and Make). This is the recipe Truobox uses to build its one-click n8n VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with n8n in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=n8n) you pick **n8n** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **1 GB of RAM** and **10 GB** of free disk.
- A domain or subdomain with an A record pointing to the VPS IP. If you don't have one yet, `<your-ip>.sslip.io` is used and HTTPS works the same.
- Ports 80, 443 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- n8n
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

With the domain up front, no questions asked:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo DOMAIN=n8n.yourdomain.com bash -s -- n8n
```

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh n8n
```

## What it installs

- Docker and Docker Compose (if missing)
- n8n with its own encryption key
- Caddy as a reverse proxy with automatic HTTPS

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

https://your-domain

The access details are also shown when you log in over SSH.

## Use your own domain

Create an A record pointing to the VPS IP and run:

```bash
truobox-domain n8n.yourdomain.com
```

## Update

```
cd /opt/n8n && docker compose pull && docker compose up -d
```

## Frequently asked questions

**Do webhooks work?**
Yes. The installer sets `WEBHOOK_URL` to your HTTPS domain, which is what Telegram, WhatsApp, Stripe and most services require.

**How much RAM does n8n need?**
It starts with 1 GB; for workflows with a lot of data or parallel executions, 2 to 4 GB is better.

**What if I lose the .env file?**
Keep a copy of `/opt/n8n/.env`: without `N8N_ENCRYPTION_KEY` the credentials n8n saved cannot be read.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs n8n and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official n8n documentation: https://docs.n8n.io/hosting/

Other apps: [Coolify](../coolify/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [Portainer](../portainer/) · [OpenClaw](../openclaw/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [Minecraft Server](../minecraft/)

<sub>install n8n on VPS · n8n self hosted · n8n docker compose · n8n with HTTPS · self-hosted Zapier alternative</sub>
