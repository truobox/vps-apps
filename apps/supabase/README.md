**English** · [Español](README.es.md)

# How to install Supabase on a VPS (Docker, HTTPS, one command)

**Supabase**: a complete backend on PostgreSQL: database, authentication, storage, APIs and realtime (an open source alternative to Firebase). This is the recipe Truobox uses to build its one-click Supabase VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with Supabase in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=supabase) you pick **Supabase** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **4 GB of RAM** and **30 GB** of free disk.
- A domain or subdomain with an A record pointing to the VPS IP. If you don't have one yet, `<your-ip>.sslip.io` is used and HTTPS works the same.
- Ports 80, 443 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- supabase
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

With the domain up front, no questions asked:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo DOMAIN=supabase.yourdomain.com bash -s -- supabase
```

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh supabase
```

## What it installs

- Docker and Docker Compose (if missing)
- Self-hosted Supabase 0.8.5, the official Docker release published by Supabase
- Keys unique to each server (JWT, ANON_KEY, SERVICE_ROLE_KEY, publishable and secret keys, and passwords) generated on first boot with the official scripts
- Caddy as a reverse proxy with automatic HTTPS; the API and Postgres stay on 127.0.0.1 only

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

https://your-domain (Studio dashboard and API at the same address; username and password in /opt/supabase/.env)

The access details are also shown when you log in over SSH.

## Use your own domain

Create an A record pointing to the VPS IP and run:

```bash
truobox-domain supabase.yourdomain.com
```

## Update

```
cd /opt/supabase && sh update.sh && docker compose pull && docker compose up -d
```

## Frequently asked questions

**Are the keys secure?**
Yes. The example keys are never used: on first boot each server generates its own JWT_SECRET, ANON_KEY, SERVICE_ROLE_KEY, publishable and secret keys and passwords with Supabase's official scripts. If any of them still had the example value, Supabase would not start.

**Where are the keys for my app?**
In `/opt/supabase/.env`. In the frontend use `ANON_KEY` or `SUPABASE_PUBLISHABLE_KEY`. `SERVICE_ROLE_KEY` and `SUPABASE_SECRET_KEY` bypass row level security (RLS): use them only on your server, never in the frontend or a mobile app.

**How do I log in to Supabase Studio?**
Open `https://your-domain` and use `DASHBOARD_USERNAME` and `DASHBOARD_PASSWORD` from `/opt/supabase/.env`.

**How do I use my own domain?**
Create an A record to the server and run `truobox-domain supabase.yourdomain.com`. It updates the certificate and Supabase's URLs, and Supabase restarts for about a minute. If `SITE_URL` points to your frontend, that value is left alone.

**How do I connect to Postgres?**
Through the pooler on ports 5432 (session) and 6543 (transaction), with the user `postgres.<POOLER_TENANT_ID>` and `POSTGRES_PASSWORD` from `/opt/supabase/.env`. They listen only on 127.0.0.1: from your computer use an SSH tunnel (`ssh -L 5432:127.0.0.1:5432 root@your-server`). To open it to the internet set `POOLER_BIND_ADDRESS=0.0.0.0` in `.env` and run `docker compose up -d`; Docker publishes the port even if the firewall blocks it.

**Why 4 GB of RAM?**
Supabase runs more than ten containers (Postgres, Auth, Storage, Realtime, Studio and others). With less memory it starts, but it becomes unstable.

**How do I update?**
With Supabase's official updater: `cd /opt/supabase && sh update.sh`, which keeps your `.env` and `docker-compose.override.yml`; then `docker compose pull && docker compose up -d`. Back up the database first.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs Supabase and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official Supabase documentation: https://supabase.com/docs/guides/self-hosting/docker

Other apps: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Portainer](../portainer/) · [OpenClaw](../openclaw/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [Minecraft Server](../minecraft/)

<sub>install Supabase on VPS · Supabase self hosted · Supabase docker compose · self-hosted Firebase alternative · Supabase with HTTPS</sub>
