**English** · [Español](README.es.md)

# How to install Coolify on a VPS (Docker, HTTPS, one command)

**Coolify**: a platform to deploy apps, databases and services from Git (a self-hosted alternative to Heroku, Vercel and Netlify). This is the recipe Truobox uses to build its one-click Coolify VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with Coolify in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=coolify) you pick **Coolify** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **2 GB of RAM** and **30 GB** of free disk.
- Ports 80, 443 (TCP, UDP), 8000, 6001, 6002 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- coolify
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh coolify
```

## What it installs

- Docker and Docker Compose (if missing)
- Coolify with its official installer, with secrets and an SSH key unique to your server
- An administrator account already created, so nobody can take the registration page before you
- Coolify's SSH access to this same server, ready to deploy here

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

http://VPS-IP:8000 (username and password in /root/coolify-admin.txt; then assign it a domain with HTTPS from Settings)

The access details are also shown when you log in over SSH.

## Update

```
From the Coolify panel (Settings > Update) or with `truobox-coolify update`.
```

## Frequently asked questions

**Coolify or EasyPanel?**
Both deploy apps on Docker with a web interface. Coolify is fully open source and has more Git integrations; EasyPanel is simpler to get started with.

**Do I need a clean VPS?**
Yes: Coolify uses ports 80 and 443 for its proxy. Install it on a VPS with no other web server.

**Where are the username and password?**
In `/root/coolify-admin.txt`. The account is created during installation, so the registration page is never left open. Change the email and password in your profile after you log in.

**Coolify says this server is not reachable**
Run `truobox-coolify repair-ssh`: it re-authorizes the key Coolify uses to log in as root, uses the server's real SSH port and tests the connection.

**What is the installer fix?**
Since Coolify 4.6.0 the official installer can pick a helper image version that does not exist. The script pins it to `latest`; if the installer is already fixed upstream, the change does nothing.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs Coolify and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official Coolify documentation: https://coolify.io/docs/

Other apps: [n8n](../n8n/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [Portainer](../portainer/) · [OpenClaw](../openclaw/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [Minecraft Server](../minecraft/)

<sub>install Coolify on VPS · Coolify self hosted · Coolify docker · self-hosted Vercel alternative · self-hosted Heroku alternative · Coolify Ubuntu</sub>
