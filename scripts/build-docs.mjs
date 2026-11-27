// Generates README.md / README.es.md, apps/<app>/README.md / README.es.md and the short
// apps/<app>/install.sh links from apps/<app>/app.json. English is the default; Spanish lives in app.json "es".
// Usage: node scripts/build-docs.mjs   (CI fails if the generated files are out of date)
import { readFileSync, writeFileSync, readdirSync, existsSync, chmodSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const write = (p, s) => writeFileSync(join(root, p), s.replace(/\r\n/g, "\n"));

const REPO = "truobox/vps-apps";
const RAW = `https://raw.githubusercontent.com/${REPO}/main`;
const utm = (path, content, lang) =>
  `https://www.truobox.com${path}?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=${content}${lang === "es" ? "-es" : ""}`;
const gb = (mb) => (mb < 1024 ? `${mb} MB` : `${mb / 1024} GB`);
const envPrefix = (lang, extra = "") => {
  const vars = [lang === "es" ? "TRUOBOX_LANG=es" : "", extra].filter(Boolean).join(" ");
  return vars ? `sudo ${vars} bash` : "sudo bash";
};
const cmd = (slug, lang, extra) => `curl -fsSL ${RAW}/install.sh | ${envPrefix(lang, extra)} -s -- ${slug}`;
const readmeName = (lang) => (lang === "es" ? "README.es.md" : "README.md");

// Order of the catalog (most searched first); apps not listed go at the end alphabetically.
const ORDER = ["n8n", "coolify", "wordpress", "supabase", "portainer", "openclaw", "easypanel", "cyberpanel", "minecraft"];
const apps = readdirSync(join(root, "apps"), { withFileTypes: true })
  .filter((d) => d.isDirectory() && existsSync(join(root, "apps", d.name, "app.json")))
  .map((d) => JSON.parse(readFileSync(join(root, "apps", d.name, "app.json"), "utf8")))
  .sort((a, b) => {
    const ia = ORDER.indexOf(a.slug), ib = ORDER.indexOf(b.slug);
    return (ia < 0 ? 99 : ia) - (ib < 0 ? 99 : ib) || a.slug.localeCompare(b.slug);
  });

// Text field in the requested language (Spanish falls back to English if a field is missing).
const tx = (a, lang, key) => (lang === "es" && a.es?.[key] !== undefined ? a.es[key] : a[key]);

const osName = (a) =>
  a.baseImage?.startsWith("debian") ? `Debian ${a.baseImage.split("-")[1]}` : `Ubuntu ${a.baseImage?.split("-")[1] ?? "24.04"}`;

const T = {
  en: {
    switcher: (base) => `**English** · [Español](${base}README.es.md)`,
    appTitle: (a) => `# How to install ${a.name} on a VPS (Docker, HTTPS, one command)`,
    appIntro: (a) =>
      `**${a.name}**: ${tx(a, "en", "what")}. This is the recipe Truobox uses to build its one-click ${a.name} VPS, and the same one you can run on any Ubuntu or Debian VPS.`,
    opt1: (a) => `## Option 1: Truobox VPS with ${a.name} in one click`,
    opt1Body: (a) =>
      `When you create your VPS at [Truobox](${utm("/apps/", a.slug, "en")}) you pick **${a.name}** and the server boots with the app installed, its own passwords and an HTTPS certificate. Log in over SSH to see how to access it.`,
    opt2: "## Option 2: on your own VPS, with one command",
    req: "Requirements:",
    os: (a) => tx(a, "en", "supportedOs") ?? `${osName(a)} (or Debian 12 / Ubuntu 22.04 and later), with root access.`,
    res: (a) => `At least **${gb(a.minRamMB)} of RAM** and **${a.minDiskGB} GB** of free disk.`,
    domain: "A domain or subdomain with an A record pointing to the VPS IP. If you don't have one yet, `<your-ip>.sslip.io` is used and HTTPS works the same.",
    ports: (a) => `Ports ${a.ports} open.`,
    withDomain: "With the domain up front, no questions asked:",
    review: "If you'd rather review the script before running it (good practice):",
    spanishNote: "Server messages are in English. For Spanish, add `TRUOBOX_LANG=es` after `sudo`.",
    installs: "## What it installs",
    secrets:
      "Passwords and keys are generated **on each server** the first time it boots; none ship in the image or as examples. Running the installer again does not change them.",
    access: "## Access",
    accessMotd: "The access details are also shown when you log in over SSH.",
    ownDomain: "## Use your own domain",
    ownDomainBody: "Create an A record pointing to the VPS IP and run:",
    yourDomain: "yourdomain.com",
    update: "## Update",
    faq: "## Frequently asked questions",
    how: "## How it's built",
    howHead: "| Folder | What it does |",
    howScripts: (a) => `Runs while the image is built: installs ${a.name} and downloads what it needs. No secrets.`,
    howFiles: "Files copied to the server as is (configuration, welcome message).",
    howOnboot: "First boot of each server: generates its own keys and leaves the app running.",
    docs: (a) => `Official ${a.name} documentation: ${a.docsUrl}`,
    others: "Other apps",
  },
  es: {
    switcher: (base) => `[English](${base}README.md) · **Español**`,
    appTitle: (a) => `# Cómo instalar ${a.name} en un VPS (Docker, HTTPS, un comando)`,
    appIntro: (a) =>
      `**${a.name}**: ${tx(a, "es", "what")}. Esta es la receta con la que Truobox arma su VPS de ${a.name} en un clic, y la misma que puedes correr en cualquier VPS con Ubuntu o Debian.`,
    opt1: (a) => `## Opción 1: VPS de Truobox con ${a.name} en un clic`,
    opt1Body: (a) =>
      `Al crear tu VPS en [Truobox](${utm("/apps/", a.slug, "es")}) eliges **${a.name}** y el servidor arranca con la app instalada, sus claves propias y el certificado HTTPS. Al entrar por SSH ves cómo acceder.`,
    opt2: "## Opción 2: en tu propio VPS, con un comando",
    req: "Requisitos:",
    os: (a) => tx(a, "es", "supportedOs") ?? `${osName(a)} (o Debian 12 / Ubuntu 22.04 en adelante), con acceso root.`,
    res: (a) => `Al menos **${gb(a.minRamMB)} de RAM** y **${a.minDiskGB} GB** libres en disco.`,
    domain: "Un dominio o subdominio con un registro A hacia la IP del VPS. Si todavía no tienes uno, se usa `<tu-ip>.sslip.io` y el HTTPS funciona igual.",
    ports: (a) => `Puertos ${a.ports} abiertos.`,
    withDomain: "Con el dominio de antemano, sin preguntas:",
    review: "Si prefieres revisar el script antes de correrlo (es buena práctica):",
    spanishNote: "`TRUOBOX_LANG=es` deja los mensajes del servidor y la bienvenida en español.",
    installs: "## Qué instala",
    secrets:
      "Las contraseñas y claves se generan **en cada servidor** la primera vez que arranca; ninguna viene en la imagen ni de ejemplo. Correr el instalador de nuevo no las cambia.",
    access: "## Acceso",
    accessMotd: "Los datos de acceso también aparecen al conectarte por SSH.",
    ownDomain: "## Usar tu propio dominio",
    ownDomainBody: "Crea un registro A hacia la IP del VPS y corre:",
    yourDomain: "tudominio.com",
    update: "## Actualizar",
    faq: "## Preguntas frecuentes",
    how: "## Cómo está hecha",
    howHead: "| Carpeta | Qué hace |",
    howScripts: (a) => `Se corre al armar la imagen: instala ${a.name} y descarga lo necesario. Sin claves.`,
    howFiles: "Archivos que se copian al servidor tal cual (configuración, mensaje de bienvenida).",
    howOnboot: "Primer arranque de cada servidor: genera sus claves y deja la app funcionando.",
    docs: (a) => `Documentación oficial de ${a.name}: ${a.docsUrl}`,
    others: "Otras apps",
  },
};

function appReadme(app, lang) {
  const L = T[lang];
  const a = { ...app, name: tx(app, lang, "name") };
  const others = apps
    .filter((o) => o.slug !== a.slug)
    .map((o) => `[${tx(o, lang, "name")}](../${o.slug}/${lang === "es" ? "README.es.md" : ""})`)
    .join(" · ");
  const fence = (s) => "```bash\n" + s + "\n```";
  return `${L.switcher("")}

${L.appTitle(a)}

${L.appIntro(a)}

${L.opt1(a)}

${L.opt1Body(a)}

${L.opt2}

${L.req}

- ${L.os(a)}
- ${L.res(a)}
${a.needsDomain ? `- ${L.domain}\n` : ""}- ${L.ports(a)}

${fence(cmd(a.slug, lang))}

${L.spanishNote}
${a.needsDomain ? `
${L.withDomain}

${fence(cmd(a.slug, lang, `DOMAIN=${a.slug}.${L.yourDomain}`))}
` : ""}
${L.review}

${fence(`curl -fsSL ${RAW}/install.sh -o install.sh
less install.sh
${lang === "es" ? "sudo TRUOBOX_LANG=es bash" : "sudo bash"} install.sh ${a.slug}`)}

${L.installs}

${tx(a, lang, "installs").map((i) => `- ${i}`).join("\n")}

${L.secrets}

${L.access}

${tx(a, lang, "access")}

${L.accessMotd}
${a.needsDomain ? `
${L.ownDomain}

${L.ownDomainBody}

${fence(`truobox-domain ${a.slug}.${L.yourDomain}`)}
` : ""}
${L.update}

\`\`\`
${tx(a, lang, "updates")}
\`\`\`

${L.faq}

${tx(a, lang, "faq").map(([q, r]) => `**${q}**\n${r}`).join("\n\n")}

${L.how}

${L.howHead}
|---|---|
| [\`scripts/\`](scripts/) | ${L.howScripts(a)} |
| [\`files/\`](files/) | ${L.howFiles} |
| [\`files/var/lib/cloud/scripts/per-instance/001_onboot\`](files/var/lib/cloud/scripts/per-instance/001_onboot) | ${L.howOnboot} |

---

${L.docs(a)}

${L.others}: ${others}

<sub>${tx(a, lang, "keywords").join(" · ")}</sub>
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

const M = {
  en: {
    title: "# One-click VPS apps: install n8n, Coolify, WordPress, Supabase and more on any VPS",
    intro: `The recipes [Truobox](${utm("/apps/", "readme-intro", "en")}) uses to build its **one-click app VPS**, open for you to use on any Ubuntu or Debian VPS. Each app is installed with Docker or its official installer, with **automatic HTTPS** and **passwords generated on each server**.`,
    apps: "## Apps",
    head: "| App | What it is | Min. RAM | Install |\n|---|---|---|---|",
    full: (c) => `The full command is \`${c}\`. Each folder has its guide: requirements, what it installs, access, updates and FAQ. Add \`TRUOBOX_LANG=es\` after \`sudo\` for server messages in Spanish.`,
    howTitle: "## How it works",
    how: [
      `**Image**: [Packer](packer/proxmox.pkr.hcl) builds a template with the app installed and its images downloaded, but **without any secrets**.`,
      "**First boot**: when a new VPS boots from that template, `001_onboot` generates its passwords and keys, sets the domain (`<your-ip>.sslip.io` until you set yours) and starts the app. Until then SSH waits, so nobody lands on a half-configured server.",
      "**Welcome**: when you log in over SSH, the message of the day shows how to access and manage the app.",
    ],
    sameSteps: "[`install.sh`](install.sh) runs the same steps, in the same order, on a VPS you already have: what's tested with the installer is what goes into the image.",
    dev: "Details for adding an app or building your own images: [DEVELOPER-GUIDE.md](DEVELOPER-GUIDE.md).",
    ctaTitle: "## Rather not manage the server?",
    cta: `At Truobox you pick the app when you create the VPS and it's ready in minutes: KVM VPS with NVMe disk, dedicated IPv4, unmetered traffic and support. [See apps](${utm("/apps/", "readme-cta", "en")}) · [See VPS plans](${utm("/vps-barato/", "readme-cta", "en")}).`,
    bench: "How does the VPS perform? See the [public benchmarks](https://github.com/truobox/vps-benchmarks).",
    creditsTitle: "## Credits and license",
    credits: "Structure and parts of the recipes adapted from [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks) (MIT); details in [NOTICE.md](NOTICE.md). This repository is released under the [MIT](LICENSE) license. Each installed app has its own license.",
    kw: "one-click apps · VPS apps · self-hosted · docker compose · install n8n on VPS · install Coolify · WordPress Docker · Supabase self-hosted · Portainer · Minecraft server VPS",
  },
  es: {
    title: "# Apps de un clic para VPS: instala n8n, Coolify, WordPress, Supabase y más en cualquier VPS",
    intro: `Las recetas con las que [Truobox](${utm("/apps/", "readme-intro", "es")}) arma sus **VPS con apps en un clic**, abiertas para que las uses en cualquier VPS con Ubuntu o Debian. Cada app se instala con Docker o con su instalador oficial, con **HTTPS automático** y **contraseñas generadas en cada servidor**.`,
    apps: "## Apps",
    head: "| App | Qué es | RAM mínima | Instalar |\n|---|---|---|---|",
    full: (c) => `El comando completo es \`${c}\`. Cada carpeta tiene su guía: requisitos, qué instala, cómo acceder, actualizar y preguntas frecuentes. \`TRUOBOX_LANG=es\` deja los mensajes del servidor en español.`,
    howTitle: "## Cómo funciona",
    how: [
      `**Imagen**: con [Packer](packer/proxmox.pkr.hcl) se arma una plantilla con la app instalada y sus imágenes descargadas, pero **sin ninguna clave**.`,
      "**Primer arranque**: cuando un VPS nuevo arranca desde esa plantilla, `001_onboot` genera sus contraseñas y claves, configura el dominio (`<tu-ip>.sslip.io` hasta que pongas el tuyo) y levanta la app. Mientras tanto el acceso por SSH espera, para que nadie entre a un servidor a medio configurar.",
      "**Bienvenida**: al entrar por SSH, el mensaje del día muestra cómo acceder y administrar la app.",
    ],
    sameSteps: "[`install.sh`](install.sh) hace los mismos pasos, en el mismo orden, sobre un VPS que ya tienes: lo que se prueba con el instalador es lo que va en la imagen.",
    dev: "Detalles para quien quiera agregar una app o armar sus propias imágenes: [DEVELOPER-GUIDE.es.md](DEVELOPER-GUIDE.es.md).",
    ctaTitle: "## ¿Prefieres no administrar el servidor?",
    cta: `En Truobox eliges la app al crear el VPS y queda lista en minutos: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver apps](${utm("/apps/", "readme-cta", "es")}) · [Ver planes VPS](${utm("/vps-barato/", "readme-cta", "es")}).`,
    bench: "¿Cómo rinde el VPS? Mira los [benchmarks públicos](https://github.com/truobox/vps-benchmarks/blob/main/README.es.md).",
    creditsTitle: "## Créditos y licencia",
    credits: "Estructura y partes de las recetas adaptadas de [digitalocean/droplet-1-clicks](https://github.com/digitalocean/droplet-1-clicks) (MIT); detalle en [NOTICE.md](NOTICE.md). Este repositorio se publica bajo [MIT](LICENSE). Cada app instalada tiene su propia licencia.",
    kw: "apps de un clic · apps para VPS · self-hosted · docker compose · instalar n8n en VPS · instalar Coolify · WordPress con Docker · Supabase self-hosted · Portainer · servidor de Minecraft en VPS",
  },
};

function mainReadme(lang) {
  const L = M[lang];
  const rows = apps.map(
    (a) =>
      `| [${tx(a, lang, "name")}](apps/${a.slug}/${lang === "es" ? "README.es.md" : ""}) | ${tx(a, lang, "what")} | ${gb(a.minRamMB)} | \`... \\| ${envPrefix(lang)} -s -- ${a.slug}\` |`,
  );
  return `<p align="center"><img src="assets/truobox-logo.svg" alt="Truobox" width="320"></p>

<p align="center">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-blue"></a>
  <a href="../../actions/workflows/lint.yml"><img alt="Lint" src="https://github.com/${REPO}/actions/workflows/lint.yml/badge.svg"></a>
</p>

<p align="center">${lang === "es" ? '<a href="README.md">English</a> · <b>Español</b>' : '<b>English</b> · <a href="README.es.md">Español</a>'}</p>

${L.title}

${L.intro}

\`\`\`bash
${cmd("n8n", lang)}
\`\`\`

${L.apps}

${L.head}
${rows.join("\n")}

${L.full(cmd("<app>", lang))}

${L.howTitle}

${L.how.map((s, i) => `${i + 1}. ${s}`).join("\n")}

${L.sameSteps}

${L.dev}

${L.ctaTitle}

${L.cta}

${L.bench}

${L.creditsTitle}

${L.credits}

<sub>${L.kw}</sub>
`;
}

for (const a of apps) {
  for (const lang of ["en", "es"]) write(`apps/${a.slug}/${readmeName(lang)}`, appReadme(a, lang));
  write(`apps/${a.slug}/install.sh`, shortLink(a));
  try { chmodSync(join(root, `apps/${a.slug}/install.sh`), 0o755); } catch {}
}
for (const lang of ["en", "es"]) write(readmeName(lang), mainReadme(lang));
console.log(`README.md + README.es.md + ${apps.length} apps x 2 languages`);
