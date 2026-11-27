**English** · [Español](README.es.md)

# How to install EasyPanel on a VPS (Docker, HTTPS, one command)

**EasyPanel**: a server control panel to deploy Docker apps with one-click templates. This is the recipe Truobox uses to build its one-click EasyPanel VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with EasyPanel in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=easypanel) you pick **EasyPanel** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **2 GB of RAM** and **20 GB** of free disk.
- Ports 80, 443, 3000 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- easypanel
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh easypanel
```

## What it installs

- Docker (if missing)
- EasyPanel through its official setup container, which enables Docker Swarm and brings its own proxy (Traefik) with HTTPS certificates

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

http://VPS-IP:3000 (then assign it a domain with HTTPS under Settings)

The access details are also shown when you log in over SSH.

## Update

```
From the EasyPanel dashboard itself, under Settings.
```

## Frequently asked questions

**Do I need a clean VPS?**
Yes: EasyPanel needs ports 80 and 443 free. The installer stops if they are already in use.

**Who is the administrator?**
The first account created at http://VPS-IP:3000. Open it and create that account as soon as the server is ready.

**How do I use my own domain?**
Create an A record to the VPS and assign it to the panel under Settings; EasyPanel issues the HTTPS certificate. Each app you deploy can have its own domain.

**Can I close port 3000 with ufw?**
It won't help: Docker publishes the port around ufw. Once the panel domain works, always use HTTPS.

**Is it free?**
EasyPanel has a free plan with limits and paid plans; check the terms on its website.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs EasyPanel and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official EasyPanel documentation: https://easypanel.io/docs

Other apps: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [Portainer](../portainer/) · [OpenClaw](../openclaw/) · [CyberPanel](../cyberpanel/) · [Minecraft Server](../minecraft/)

<sub>install EasyPanel on VPS · EasyPanel self hosted · EasyPanel Ubuntu · Docker control panel for VPS · self-hosted Heroku alternative</sub>
