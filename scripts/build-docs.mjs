// Generates README.md, apps/<app>/README.md and the short apps/<app>/install.sh links from apps/<app>/app.json.
// Usage: node scripts/build-docs.mjs   (CI fails if the generated files are out of date)
import { readFileSync, writeFileSync, readdirSync, existsSync, chmodSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const write = (p, s) => writeFileSync(join(root, p), s.replace(/\r\n/g, "\n"));

const REPO = "truobox/vps-apps";
const RAW = `https://raw.githubusercontent.com/${REPO}/main`;
const utm = (path, content) =>
  `https://www.truobox.com${path}?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=${content}`;
const gb = (mb) => (mb < 1024 ? `${mb} MB` : `${mb / 1024} GB`);
const cmd = (slug) => `curl -fsSL ${RAW}/install.sh | sudo bash -s -- ${slug}`;

// Order of the catalog (most searched first); apps not listed go at the end alphabetically.
const ORDER = ["n8n", "coolify", "wordpress", "supabase", "portainer", "openclaw", "easypanel", "cyberpanel", "minecraft"];
const apps = readdirSync(join(root, "apps"), { withFileTypes: true })
  .filter((d) => d.isDirectory() && existsSync(join(root, "apps", d.name, "app.json")))
  .map((d) => JSON.parse(readFileSync(join(root, "apps", d.name, "app.json"), "utf8")))
  .sort((a, b) => {
    const ia = ORDER.indexOf(a.slug), ib = ORDER.indexOf(b.slug);
    return (ia < 0 ? 99 : ia) - (ib < 0 ? 99 : ib) || a.slug.localeCompare(b.slug);
  });

const os = (a) =>
  a.baseImage?.startsWith("debian") ? `Debian ${a.baseImage.split("-")[1]}` : `Ubuntu ${a.baseImage?.split("-")[1] ?? "24.04"}`;

function appReadme(a) {
  const others = apps.filter((o) => o.slug !== a.slug).map((o) => `[${o.name}](../${o.slug}/)`).join(" · ");
  const domain = a.needsDomain
    ? `- Un dominio o subdominio con un registro A hacia la IP del VPS. Si todavía no tienes uno, se usa \`<tu-ip>.sslip.io\` y el HTTPS funciona igual.\n`
    : "";
  return `# Instalar ${a.name} en un VPS

**${a.name}**: ${a.what}. Esta es la receta con la que Truobox arma su VPS de ${a.name} en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.

## Opción 1: VPS de Truobox con ${a.name} en un clic

Al crear tu VPS en [Truobox](${utm("/apps/", a.slug)}) eliges **${a.name}** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.

## Opción 2: en tu propio VPS, con un comando

Requisitos:

- ${a.supportedOs ?? `${os(a)} (o Debian 12 / Ubuntu 22.04 en adelante)`}, con acceso root.
- Al menos **${gb(a.minRamMB)} de RAM** y **${a.minDiskGB} GB** libres en disco.
${domain}- Puertos ${a.ports} abiertos.

\`\`\`bash
${cmd(a.slug)}
\`\`\`
${a.needsDomain ? `
Con el dominio de antemano, sin preguntas:

\`\`\`bash
curl -fsSL ${RAW}/install.sh | sudo DOMAIN=${a.slug}.tudominio.com bash -s -- ${a.slug}
\`\`\`
` : ""}
Si prefieres revisar el script antes de correrlo (es buena práctica):

\`\`\`bash
curl -fsSL ${RAW}/install.sh -o install.sh
less install.sh
sudo bash install.sh ${a.slug}
\`\`\`

## Qué instala

${a.installs.map((i) => `- ${i}`).join("\n")}

Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.

## Acceso

${a.access}

Los datos de acceso también aparecen al conectarte por SSH.
${a.needsDomain ? `
## Usar tu propio dominio

Crea un registro A hacia la IP del VPS y corre:

\`\`\`bash
truobox-domain ${a.slug}.tudominio.com
\`\`\`
` : ""}
## Actualizar

\`\`\`
${a.updates}
\`\`\`

## Preguntas frecuentes

${a.faq.map(([q, r]) => `**${q}**\n${r}`).join("\n\n")}

## Cómo está hecha

| Carpeta | Qué hace |
|---|---|
| [\`scripts/\`](scripts/) | Se corre al armar la imagen: instala ${a.name} y descarga lo necesario. Sin claves. |
| [\`files/\`](files/) | Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida). |
| [\`files/var/lib/cloud/scripts/per-instance/001_onboot\`](files/var/lib/cloud/scripts/per-instance/001_onboot) | Primer arranque de cada servidor: genera sus claves y deja la app funcionando. |

---

Documentación oficial de ${a.name}: ${a.docsUrl}

Otras apps: ${others}

<sub>${a.keywords.join(" · ")}</sub>
`;
}

function shortLink(a) {
  return `#!/usr/bin/env bash
# Short link kept for compatibility: installs ${a.name} with the universal installer.
#   curl -fsSL ${RAW}/apps/${a.slug}/install.sh | sudo bash
set -euo pipefail
curl -fsSL ${RAW}/install.sh | bash -s -- ${a.slug}
`;
}

function mainReadme() {
  const rows = apps.map(
    (a) => `| [${a.name}](apps/${a.slug}/) | ${a.what} | ${gb(a.minRamMB)} | \`... \\| sudo bash -s -- ${a.slug}\` |`,
  );
  return `<p align="center"><img src="assets/truobox-logo.svg" alt="Truobox" width="320"></p>

<p align="center">
  <a href="LICENSE"><img alt="Licencia MIT" src="https://img.shields.io/badge/licencia-MIT-blue"></a>
  <a href="../../actions/workflows/lint.yml"><img alt="Lint" src="https://github.com/${REPO}/actions/workflows/lint.yml/badge.svg"></a>
</p>

# Apps de un clic para VPS: n8n, Coolify, WordPress, Supabase y más

Las recetas con las que [Truobox](${utm("/apps/", "readme-intro")}) arma sus **VPS con apps en un clic**, abiertas para que las uses en cualquier VPS con Ubuntu o Debian. Cada app se instala con Docker o con su instalador oficial, con **HTTPS automático** y **contraseñas generadas en cada servidor**.

\`\`\`bash
${cmd("n8n")}
\`\`\`

## Apps

| App | Qué es | RAM mínima | Instalar |
|---|---|---|---|
${rows.join("\n")}

El comando completo es \`${cmd("<app>")}\`. Cada carpeta tiene su guía: requisitos, qué instala, cómo acceder, actualizar y preguntas frecuentes.

## Cómo funciona

Cada app sigue el mismo modelo que usan los marketplaces de los grandes proveedores cloud:

1. **Imagen**: con [Packer](packer/proxmox.pkr.hcl) se arma una plantilla con la app instalada y sus imágenes descargadas, pero **sin ninguna clave**.
2. **Primer arranque**: cuando un VPS nuevo arranca desde esa plantilla, \`001_onboot\` genera sus contraseñas y claves, configura el dominio (\`<tu-ip>.sslip.io\` hasta que pongas el tuyo) y levanta la app. Mientras tanto el acceso por SSH espera, para que nadie entre a un servidor a medio configurar.
3. **Bienvenida**: al entrar por SSH, el mensaje del día muestra cómo acceder y administrar la app.

[\`install.sh\`](install.sh) hace los mismos pasos, en el mismo orden, sobre un VPS que ya tienes: lo que se prueba con el instalador es lo que va en la imagen.

Detalles para quien quiera agregar una app o armar sus propias imágenes: [DEVELOPER-GUIDE.md](DEVELOPER-GUIDE.md).

## ¿Prefieres no administrar el servidor?

En Truobox eliges la app al crear el VPS y queda lista en minutos: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver apps](${utm("/apps/", "readme-cta")}) · [Ver planes VPS](${utm("/vps-barato/", "readme-cta")}).

¿Cómo rinde el VPS? Mira los [benchmarks públicos](https://github.com/truobox/vps-benchmarks).

## Créditos y licencia

Estructura y partes de las recetas adaptadas de [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks) (MIT); detalle en [NOTICE.md](NOTICE.md). Este repositorio se publica bajo [MIT](LICENSE). Cada app instalada tiene su propia licencia.
`;
}

for (const a of apps) {
  write(`apps/${a.slug}/README.md`, appReadme(a));
  write(`apps/${a.slug}/install.sh`, shortLink(a));
  try { chmodSync(join(root, `apps/${a.slug}/install.sh`), 0o755); } catch {}
}
write("README.md", mainReadme());
console.log(`README.md + ${apps.length} apps`);
