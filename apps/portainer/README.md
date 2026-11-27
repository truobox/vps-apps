**English** · [Español](README.es.md)

# How to install Portainer on a VPS (Docker, HTTPS, one command)

**Portainer**: a web UI to manage Docker containers, images, volumes and networks. This is the recipe Truobox uses to build its one-click Portainer VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with Portainer in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=portainer) you pick **Portainer** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **512 MB of RAM** and **5 GB** of free disk.
- A domain or subdomain with an A record pointing to the VPS IP. If you don't have one yet, `<your-ip>.sslip.io` is used and HTTPS works the same.
- Ports 80, 443 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- portainer
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

With the domain up front, no questions asked:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo DOMAIN=portainer.yourdomain.com bash -s -- portainer
```

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh portainer
```

## What it installs

- Docker and Docker Compose (if missing)
- Portainer CE (LTS release)
- Caddy as a reverse proxy with automatic HTTPS

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

https://your-domain

The access details are also shown when you log in over SSH.

## Use your own domain

Create an A record pointing to the VPS IP and run:

```bash
truobox-domain portainer.yourdomain.com
```

## Update

```
cd /opt/portainer && docker compose pull && docker compose up -d
```

## Frequently asked questions

**It won't let me create the admin user**
Portainer locks the setup if 5 minutes pass without creating it. Run `cd /opt/portainer && docker compose restart portainer` and open it again.

**Can I deploy other apps from Portainer?**
Yes, under Stacks you paste a docker-compose file and it starts it. Note that Caddy already uses ports 80 and 443.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs Portainer and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official Portainer documentation: https://docs.portainer.io/

Other apps: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [OpenClaw](../openclaw/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [Minecraft Server](../minecraft/)

<sub>install Portainer on VPS · Portainer self hosted · Portainer docker compose · Portainer with HTTPS · Docker web UI</sub>
