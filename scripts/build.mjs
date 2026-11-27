// Builds apps/<slug>/{install.sh, docker-compose.yml, README.md} and README.md from src/.
// Each install.sh is self-contained (common.sh and the compose file are inlined) so it works with `curl | bash`.
// Usage: node scripts/build.mjs
import { readFileSync, writeFileSync, mkdirSync, existsSync, chmodSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const read = (p) => readFileSync(join(root, p), "utf8").replace(/\r\n/g, "\n");
const write = (p, s) => {
  mkdirSync(dirname(join(root, p)), { recursive: true });
  writeFileSync(join(root, p), s.replace(/\r\n/g, "\n"));
};

const REPO = "truobox/vps-apps";
const RAW = `https://raw.githubusercontent.com/${REPO}/main`;
const SITE = (content) =>
  `https://www.truobox.com/apps/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=${content}`;
const VPS = (content) =>
  `https://www.truobox.com/vps-barato/?utm_source=github&utm_medium=referral&utm_campaign=vps-apps&utm_content=${content}`;

const apps = JSON.parse(read("src/apps.json"));
const common = read("src/common.sh");
const gb = (mb) => (mb < 1024 ? `${mb} MB` : `${mb / 1024} GB`);

function installer(app) {
  const body = read(`src/apps/${app.slug}/install.sh`);
  const composePath = `src/apps/${app.slug}/docker-compose.yml`;
  const compose = existsSync(join(root, composePath)) ? read(composePath) : null;
  const writeCompose = compose
    ? `\nwrite_compose() {\n  cat > docker-compose.yml <<'COMPOSE_EOF'\n${compose.trimEnd()}\nCOMPOSE_EOF\n}\n`
    : "";
  return `#!/usr/bin/env bash
# Instalador de ${app.name} para VPS con Ubuntu o Debian.
# https://github.com/${REPO}/tree/main/apps/${app.slug}
#
# Uso:  curl -fsSL ${RAW}/apps/${app.slug}/install.sh | sudo bash
#
# Archivo generado por scripts/build.mjs desde src/: no lo edites a mano.

APP_NAME=${JSON.stringify(app.name)}
APP_SLUG=${JSON.stringify(app.slug)}
MIN_RAM_MB=${app.minRamMB}
MIN_DISK_GB=${app.minDiskGB}

${common.trimEnd()}
${writeCompose}
# --- ${app.slug} ---
${body.trimEnd()}

main "$@"
`;
}

function appReadme(app) {
  const url = `${RAW}/apps/${app.slug}/install.sh`;
  const usesDomain = read(`src/apps/${app.slug}/install.sh`).includes("ask_domain");
  const others = apps.filter((a) => a.slug !== app.slug).map((a) => `[${a.name}](../${a.slug}/)`).join(" · ");
  return `# Instalar ${app.name} en un VPS con un comando

Instalador para poner **${app.name}**, ${app.what}, en un VPS con Ubuntu o Debian${usesDomain ? ", con certificado HTTPS automático" : ""}. Está basado en la receta con la que Truobox instala ${app.name} en un clic en sus VPS.

## Requisitos

- VPS con Ubuntu 22.04 o posterior, o Debian 12 o posterior, con acceso root.
- Al menos **${gb(app.minRamMB)} de RAM** y **${app.minDiskGB} GB de disco** libres.
${usesDomain ? `- Un dominio o subdominio apuntando a la IP del VPS (registro A). Si todavía no tienes uno, el instalador usa \`<tu-ip>.sslip.io\` y el HTTPS funciona igual.\n` : ""}- Puertos ${app.ports} abiertos.

## Instalación

Conéctate al VPS por SSH y corre:

\`\`\`bash
curl -fsSL ${url} | sudo bash
\`\`\`
${usesDomain ? `
Para no responder preguntas, pasa el dominio de antemano:

\`\`\`bash
curl -fsSL ${url} | sudo DOMAIN=${app.slug}.tudominio.com bash
\`\`\`
` : ""}
Si prefieres revisarlo antes de correrlo (es buena práctica):

\`\`\`bash
curl -fsSL ${url} -o install.sh
less install.sh
sudo bash install.sh
\`\`\`

## Qué instala

${app.installs.map((i) => `- ${i}`).join("\n")}

Todo queda en \`/opt/${app.slug}\`. Las contraseñas y claves se generan al azar en el primer arranque y se guardan en \`/opt/${app.slug}/.env\` (solo las puede leer root). Correr el instalador de nuevo no las cambia.
${existsSync(join(root, `src/apps/${app.slug}/docker-compose.yml`)) ? `\nEl [\`docker-compose.yml\`](docker-compose.yml) que se usa está en esta carpeta.\n` : ""}
## Acceso

${app.access}

## Actualizar

\`\`\`
${app.updates}
\`\`\`

## Preguntas frecuentes

${app.faq.map(([q, a]) => `**${q}**\n${a}`).join("\n\n")}

## ${app.name} ya instalado, sin administrar nada

En [Truobox](${SITE(app.slug)}) eliges ${app.name} al crear el VPS y queda instalado en un clic: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver planes VPS](${VPS(app.slug)}).

---

Documentación oficial de ${app.name}: ${app.docsUrl}

Otros instaladores: ${others}

<sub>${app.keywords.join(" · ")}</sub>
`;
}

function mainReadme() {
  const rows = apps.map(
    (a) => `| [${a.name}](apps/${a.slug}/) | ${a.what} | ${gb(a.minRamMB)} | \`curl -fsSL ${RAW}/apps/${a.slug}/install.sh \\| sudo bash\` |`,
  );
  return `<p align="center"><img src="assets/truobox-logo.svg" alt="Truobox" width="320"></p>

# Instaladores de apps para VPS: n8n, Coolify, WordPress, Supabase, Portainer y más

Instala apps self-hosted en tu VPS con **un solo comando**: Docker, contraseñas generadas al azar y **HTTPS automático** con Caddy. Están basadas en las recetas de las apps de un clic de [Truobox](${SITE("readme-intro")}) y sirven para cualquier VPS con Ubuntu o Debian.

## Apps

| App | Qué es | RAM mínima | Comando |
|---|---|---|---|
${rows.join("\n")}

Cada carpeta tiene su guía con requisitos, qué instala, cómo actualizar y preguntas frecuentes.

## Cómo funcionan

- **Un archivo por app**, sin dependencias: se puede leer entero antes de correrlo.
- **Docker oficial**: si no está instalado, se instala con \`get.docker.com\`.
- **HTTPS sin configurar nada**: Caddy pide el certificado de Let's Encrypt. Sin dominio propio, se usa \`<tu-ip>.sslip.io\`.
- **Secretos propios**: cada instalación genera sus contraseñas y claves; ninguna viene de ejemplo. Quedan en \`/opt/<app>/.env\`, con permisos solo para root.
- **Se puede correr de nuevo**: repetir el instalador no cambia las claves ni borra datos.
- **Sin preguntas**: pasa las respuestas como variables (\`DOMAIN=…\`) y agrega \`NONINTERACTIVE=1\` para usarlo en scripts o cloud-init.

## ¿Prefieres no administrar el servidor?

En Truobox eliges la app al crear el VPS y queda instalada: VPS KVM con disco NVMe, IPv4 dedicada, tráfico ilimitado y soporte en español. [Ver apps](${SITE("readme-cta")}) · [Ver planes VPS](${VPS("readme-cta")}).

¿Cómo rinde el VPS? Mira los [benchmarks públicos](https://github.com/truobox/vps-benchmarks).

## Contribuir

Los instaladores se generan desde \`src/\` con \`node scripts/build.mjs\`: edita \`src/common.sh\`, \`src/apps.json\` o \`src/apps/<app>/\`, nunca \`apps/\` directamente. Si un instalador falla, [abre un issue](../../issues) con tu sistema operativo y la salida.

## Licencia

[MIT](LICENSE). Cada app instalada tiene su propia licencia.
`;
}

for (const app of apps) {
  const sh = `apps/${app.slug}/install.sh`;
  write(sh, installer(app));
  try { chmodSync(join(root, sh), 0o755); } catch {}
  const composePath = `src/apps/${app.slug}/docker-compose.yml`;
  if (existsSync(join(root, composePath))) write(`apps/${app.slug}/docker-compose.yml`, read(composePath));
  write(`apps/${app.slug}/README.md`, appReadme(app));
}
write("README.md", mainReadme());
console.log(`README.md + ${apps.length} apps`);
