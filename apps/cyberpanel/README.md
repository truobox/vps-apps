**English** · [Español](README.es.md)

# How to install CyberPanel on a VPS (Docker, HTTPS, one command)

**CyberPanel**: a free hosting control panel with OpenLiteSpeed for websites, email, DNS and databases. This is the recipe Truobox uses to build its one-click CyberPanel VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with CyberPanel in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=cyberpanel) you pick **CyberPanel** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 20.04, 22.04, 24.04 and 26.04 (x86_64); CyberPanel also supports AlmaLinux 8, 9 and 10, which this installer does not cover
- At least **2 GB of RAM** and **20 GB** of free disk.
- Ports 80, 443, 8090, 7080 (OpenLiteSpeed WebAdmin); SMTP/POP3/IMAP 25, 465, 587, 110, 143, 993, 995; FTP 21, 40110-40210; DNS 53 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- cyberpanel
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh cyberpanel
```

## What it installs

- CyberPanel with OpenLiteSpeed, MariaDB, Postfix, Dovecot, PowerDNS and Pure-FTPd, using its official installer
- Memcached and Redis with their PHP extensions
- An administrator password generated at random on each server, saved in a file only root can read
- firewalld as the firewall (CyberPanel replaces ufw)

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

https://VPS-IP:8090 (user admin, password in /etc/cyberpanel/adminPass)

The access details are also shown when you log in over SSH.

## Update

```
sh <(curl -fsSL https://raw.githubusercontent.com/usmannasir/cyberpanel/stable/preUpgrade.sh)
```

## Frequently asked questions

**Which operating system do I need?**
A clean VPS with 64-bit (x86_64) Ubuntu 20.04, 22.04, 24.04 or 26.04. The Truobox image uses Ubuntu 24.04. Do not install it on a server that already has another panel, Docker or a web server.

**How long does it take?**
Between 10 and 20 minutes: the official installer runs on your server's first boot. Meanwhile SSH access waits; when you log in, the welcome message tells you whether it finished.

**Where is the admin password?**
It is generated at random on each server and saved in `/etc/cyberpanel/adminPass`, which only root can read. To change it: `adminPass 'your-new-password'`.

**Why does the browser warn about the certificate?**
The panel on port 8090 uses a self-signed certificate until you assign it a domain from SSL > Hostname SSL.

**CyberPanel or cPanel?**
CyberPanel is free and uses OpenLiteSpeed; cPanel needs a paid license and has a bigger ecosystem. For a few sites of your own, CyberPanel is enough.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs CyberPanel and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official CyberPanel documentation: https://cyberpanel.net/KnowledgeBase/

Other apps: [n8n](../n8n/) · [Coolify](../coolify/) · [WordPress](../wordpress/) · [Supabase](../supabase/) · [Portainer](../portainer/) · [OpenClaw](../openclaw/) · [EasyPanel](../easypanel/) · [Minecraft Server](../minecraft/)

<sub>install CyberPanel on VPS · CyberPanel OpenLiteSpeed · CyberPanel Ubuntu 24.04 · free hosting control panel for VPS · free cPanel alternative</sub>
