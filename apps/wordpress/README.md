**English** · [Español](README.es.md)

# How to install WordPress on a VPS (Docker, HTTPS, one command)

**WordPress**: the world's most popular content management system. This is the recipe Truobox uses to build its one-click WordPress VPS, and the same one you can run on any Ubuntu or Debian VPS.

## Option 1: Truobox VPS with WordPress in one click

When you create your VPS at [Truobox](https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=wordpress) you pick **WordPress** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.

## Option 2: on your own VPS, with one command

Requirements:

- Ubuntu 24.04 (or Debian 12 / Ubuntu 22.04 and later), with root access.
- At least **1 GB of RAM** and **20 GB** of free disk.
- A domain or subdomain with an A record pointing to the VPS IP. If you don't have one yet, `<your-ip>.sslip.io` is used and HTTPS works the same.
- Ports 80, 443 open.

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo bash -s -- wordpress
```

Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.

With the domain up front, no questions asked:

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh | sudo DOMAIN=wordpress.yourdomain.com bash -s -- wordpress
```

If you'd rather review the script before running it (good practice):

```bash
curl -fsSL https://raw.githubusercontent.com/truobox/vps-apps/main/install.sh -o install.sh
less install.sh
sudo bash install.sh wordpress
```

## What it installs

- Docker and Docker Compose (if missing)
- Official WordPress (Apache + PHP) with MariaDB 11.4 LTS and database passwords unique to your server
- Caddy as a reverse proxy with automatic HTTPS
- WP-CLI ready to use and basic hardening: no PHP in uploads, XML-RPC blocked and the file editor disabled

Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.

## Access

https://your-domain

The access details are also shown when you log in over SSH.

## Use your own domain

Create an A record pointing to the VPS IP and run:

```bash
truobox-domain wordpress.yourdomain.com
```

## Update

```
WordPress, themes and plugins update from the WordPress dashboard (minor security releases are automatic). PHP, web server and database: cd /opt/wordpress && docker compose pull && docker compose up -d
```

## Frequently asked questions

**Does it work for WooCommerce?**
Yes. For a store with real traffic, 2 GB of RAM or more and a caching plugin are recommended.

**Where are my files?**
In `/opt/wordpress/html` (themes, plugins and uploads in `wp-content`), reachable over SFTP with your server user. The database lives in the `wordpress_db_data` volume; to back it up: `cd /opt/wordpress && docker compose exec -T db sh -c 'mariadb-dump -uwordpress -p"$MARIADB_PASSWORD" wordpress' > backup.sql`.

**How do I change the domain?**
Create an A record to the server and run `truobox-domain www.yourdomain.com`: the certificate and the WordPress address change on their own. To fix old links inside your posts: `cd /opt/wordpress && docker compose run --rm cli wp search-replace https://old-domain https://www.yourdomain.com`.

**Why don't Jetpack or the WordPress mobile app work?**
They need XML-RPC, which is blocked because it is the favorite target of password attacks. To open it, remove the `xmlrpc.php` block from `/opt/wordpress/config/apache-hardening.conf` and run `cd /opt/wordpress && docker compose restart wordpress`.

**Can WordPress send email?**
The server does not include a mail server. Install an SMTP plugin (for example WP Mail SMTP) with your email account so notifications and password resets get delivered.

**What if I lose the .env file?**
Keep a copy of `/opt/wordpress/.env`: MariaDB only reads those passwords when it creates the database, so without them WordPress cannot connect.

**What if I'd rather not manage the server?**
Truobox offers managed WordPress hosting, with backups and updates included.

## How it's built

| Folder | What it does |
|---|---|
| [`scripts/`](scripts/) | Runs while the image is built: installs WordPress and downloads what it needs. No secrets. |
| [`files/`](files/) | Files copied to the server as is (configuration, welcome message). |
| [`files/var/lib/cloud/scripts/per-instance/001_onboot`](files/var/lib/cloud/scripts/per-instance/001_onboot) | First boot of each server: generates its own keys and leaves the app running. |

---

Official WordPress documentation: https://hub.docker.com/_/wordpress

Other apps: [n8n](../n8n/) · [Coolify](../coolify/) · [Supabase](../supabase/) · [Portainer](../portainer/) · [OpenClaw](../openclaw/) · [EasyPanel](../easypanel/) · [CyberPanel](../cyberpanel/) · [Minecraft Server](../minecraft/)

<sub>install WordPress on VPS · WordPress self hosted · WordPress docker compose · WordPress with HTTPS on VPS · WordPress Ubuntu VPS</sub>
