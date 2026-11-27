**English** · [Español](README.es.md)

# How to install OpenClaw on a VPS (Docker, HTTPS, one command)

**OpenClaw**: a personal AI assistant that runs on your own server and connects to your channels. This is the recipe Truobox uses to build its one-click OpenClaw VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with OpenClaw in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=openclaw) you pick **OpenClaw** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **2 GB of RAM** and **15 GB** of free disk.
- A domain or subdomain with an A record pointing to the VPS IP. If you don't have one yet, `<your-ip>.sslip.io` is used and HTTPS works the same.
- Ports 80, 443 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- openclaw
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

With the domain up front, no questions asked:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo DOMAIN=openclaw.yourdomain.com bash -s -- openclaw
```

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh openclaw
```

## What it installs

- Docker and Docker Compose (if missing)
- The OpenClaw gateway (official image) with an access token unique to your server
- Caddy as a reverse proxy with automatic HTTPS
- The `openclaw`, `openclaw-setup` (AI key) and `openclaw-pair` (pair your browser) commands

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

https://your-domain (with the gateway token shown when you log in over SSH)

The access details are also shown when you log in over SSH.

## Use your own domain

Create an A record pointing to the VPS IP and run:

```bash
truobox-domain openclaw.yourdomain.com
```

## Update

```
cd /opt/openclaw && docker compose pull && docker compose up -d
```

## Frequently asked questions

**How do I add my AI key?**
Log in over SSH and run `openclaw-setup`: choose Anthropic, OpenAI or OpenRouter, paste the key and the provider's default model is set up. The "Other" option opens OpenClaw's wizard for every other provider and subscription.

**The panel says "pairing required", what do I do?**
It is normal the first time you open it from a new browser. Leave the panel open and run `openclaw-pair` over SSH to approve it.

**Where is the gateway token?**
In `/opt/openclaw/.env` (`GATEWAY_TOKEN`) and in the message you see when you log in over SSH. It is unique to your server and is kept even if you run the installer again.

**Can I use the OpenClaw commands?**
Yes. `openclaw <command>` runs the CLI inside the container with your token, for example `openclaw status`, `openclaw channels add` or `openclaw tui`.

**What happens when I update?**
When the new image starts, OpenClaw checks and migrates its data by itself. Your settings, AI key and token are kept in the Docker volumes.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs OpenClaw and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official OpenClaw documentation: https://docs.openclaw.ai/install/docker

Other apps: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [Portainer](../portainer/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [Minecraft Server](../minecraft/)

<sub>install OpenClaw on VPS · OpenClaw self hosted · OpenClaw docker compose · self-hosted AI assistant · OpenClaw with HTTPS</sub>
