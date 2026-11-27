// Merges the settings this server needs into OpenClaw's openclaw.json, keeping everything else.
// Runs as the one-shot `openclaw-init` service before the gateway starts (see docker-compose.yml).
//
// - gateway.controlUi.allowedOrigins: https://<DOMAIN>, so the Control UI loads through Caddy.
//   The origin added on the previous run is replaced, so a domain change drops the old one.
// - gateway.trustedProxies: Caddy's fixed address, so forwarded requests are attributed to the
//   real client (required since OpenClaw 2026.11.10, otherwise 403 proxy_attribution_required).
"use strict";
const fs = require("fs");
const path = require("path");

const dir = "/home/node/.openclaw";
const file = path.join(dir, "openclaw.json");
const marker = path.join(dir, ".truobox-origin");
const domain = (process.env.DOMAIN || "").trim();
const proxy = (process.env.TRUSTED_PROXY || "").trim();
if (!domain || !proxy) {
  console.error("gateway-config: DOMAIN and TRUSTED_PROXY are required");
  process.exit(1);
}

const obj = (v) => (v && typeof v === "object" && !Array.isArray(v) ? v : {});
const list = (v) => (Array.isArray(v) ? v : []);

fs.mkdirSync(dir, { recursive: true });
const config = fs.existsSync(file) ? JSON.parse(fs.readFileSync(file, "utf8")) : {};
const previous = fs.existsSync(marker) ? fs.readFileSync(marker, "utf8").trim() : "";
const origin = `https://${domain}`;

config.gateway = obj(config.gateway);
config.gateway.mode ??= "local";
config.gateway.controlUi = obj(config.gateway.controlUi);
const origins = list(config.gateway.controlUi.allowedOrigins).filter((o) => o !== previous && o !== origin);
config.gateway.controlUi.allowedOrigins = [origin, ...origins];
config.gateway.trustedProxies = Array.from(new Set([...list(config.gateway.trustedProxies), proxy]));

const tmp = `${file}.tmp`;
fs.writeFileSync(tmp, JSON.stringify(config, null, 2) + "\n", { mode: 0o600 });
fs.renameSync(tmp, file);
fs.writeFileSync(marker, origin + "\n");

// The gateway runs as `node` (uid 1000). Fresh volumes are created as root, so the state folder,
// the workspace mount point and the cron folder are handed to it (top level only, never recursive).
for (const sub of ["workspace", "cron"]) fs.mkdirSync(path.join(dir, sub), { recursive: true });
for (const p of [dir, file, marker, path.join(dir, "workspace"), path.join(dir, "cron")]) fs.chownSync(p, 1000, 1000);
console.log(`gateway-config: allowedOrigins includes ${origin}, trustedProxies includes ${proxy}`);
