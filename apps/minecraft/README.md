**English** · [Español](README.es.md)

# How to install Minecraft Server on a VPS (Docker, HTTPS, one command)

**Minecraft Server**: a Minecraft Java Edition server (Vanilla, Paper, Fabric or Forge). This is the recipe Truobox uses to build its one-click Minecraft Server VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with Minecraft Server in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=minecraft) you pick **Minecraft Server** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **2 GB of RAM** and **10 GB** of free disk.
- Ports 25565 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- minecraft
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh minecraft
```

## What it installs

- Docker and Docker Compose (if missing)
- Minecraft Java Edition server (Paper by default) with the itzg/minecraft-server image
- Java memory sized to your VPS RAM and recommended performance flags
- RCON console with its own password, without exposing the port to the internet
- The world saved in /opt/minecraft/data, easy to back up

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

your-VPS-IP:25565 from Minecraft Java Edition (Multiplayer > Add Server)

The access details are also shown when you log in over SSH.

## Update

```
cd /opt/minecraft && docker compose pull && docker compose up -d (with MC_VERSION=LATEST it picks up the latest Minecraft release)
```

## Frequently asked questions

**How much RAM does it need?**
2 GB for a few players on Vanilla or Paper; 4 to 8 GB with mods (Forge, Fabric) or more than 10 players. The installer gives Java about 75 % of the VPS RAM; change it with MEMORY in /opt/minecraft/.env.

**Paper or Vanilla?**
Paper performs better and supports plugins; Vanilla is the official, unmodified server. The installer uses Paper; to switch, set SERVER_TYPE=VANILLA (or FABRIC, FORGE) in /opt/minecraft/.env and run docker compose up -d.

**How do I change the Minecraft version?**
Set the version in MC_VERSION inside /opt/minecraft/.env (for example 1.21.4, or LATEST) and run `cd /opt/minecraft && docker compose up -d`. Take a backup first: a world opened in a newer version no longer opens in an older one.

**Why are my server.properties changes lost?**
Name, players, game mode, difficulty and memory are read from /opt/minecraft/.env on every start. Change them there; the rest of server.properties in /opt/minecraft/data is kept.

**How do I back up the world?**
Stop the server and compress the data folder: `cd /opt/minecraft && docker compose stop && tar czf /root/minecraft-$(date +%F).tar.gz data && docker compose start`.

**Does it work with Bedrock (phones and consoles)?**
This installer is for Java Edition. For Bedrock there is the itzg/minecraft-bedrock-server image.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs Minecraft Server and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official Minecraft Server documentation: https://docker-minecraft-server.readthedocs.io/

Other apps: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [Portainer](../portainer/) · [OpenClaw](../openclaw/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/)

<sub>Minecraft server hosting · how to make a Minecraft server on VPS · Minecraft Paper server VPS · Minecraft server docker compose · self hosted Minecraft server</sub>
