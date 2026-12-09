#!/usr/bin/env node
/**
 * Build and sign the status bar sticker list from a folder of packs, for
 * testing before the admin's Status bar page publishes them.
 *
 *   node tools/sign-status.mjs <src> <out> --key @$HOME/.mindberzerk/pack-signing.key
 *
 * <src>/<pack-id>/pack.json   {"version":1,"from":"2026-12-08","tier":"free",
 *                              "accent":"#2F6FDB","names":{"en":"Byte"},
 *                              "defaultFor":["kali-linux"],"minAppVersion":63}
 * <src>/<pack-id>/<role>.svg  one per role: buddy, rider, happy, sleepy,
 *                              charging, battery, background, wifi, cell, mute
 *                              (.svg, .png or .webp). rider is required.
 *
 * pack.json may carry a "bar" object dressing the bar itself:
 *   {"background": {"kind": "color"|"image"|"none", "color": "#rrggbb", "alpha": 0.8, "fit": "cover"|"repeat"},
 *    "battery": {"style": "pill"|"outline"|"segments"|"capsule"|"ascii"|"image",
 *                "frame": "#rrggbb", "fill": "#rrggbb", "low": "#rrggbb", "text": "#rrggbb",
 *                "percent": "inside"|"beside"|"none", "segments": 5, "inset": [l, t, r, b]},
 *    "icons": {"style": "filled"|"rounded"|"outlined", "color": "#rrggbb"},
 *    "clock": {"color": "#rrggbb", "bold": true, "mono": false}}
 * The phone drops any value it does not know and draws that part plainly.
 *
 * Writes <out>/g-launcher/status/stickers.json + stickers.sig and each pack's
 * files under <out>/g-launcher/status/<id>/v<version>/, ready to upload to the
 * bucket root. The rules match StatusStickers.kt; edit them together.
 *
 * Zero dependencies, like sign-pack.mjs.
 */

import { createHash, sign, createPrivateKey } from 'node:crypto';
import { readFileSync, writeFileSync, readdirSync, statSync, mkdirSync, copyFileSync } from 'node:fs';
import { join, extname, basename } from 'node:path';

const FORMAT_VERSION = 1;
const KEY_ID = 'mh-2026-07';
const MAX_PACK_BYTES = 150 * 1024;
const ROLES = ['buddy', 'rider', 'happy', 'sleepy', 'charging', 'battery', 'background', 'wifi', 'cell', 'mute'];
const EXTS = ['.svg', '.png', '.webp'];
const SAFE_ID = /^[a-z][a-z0-9-]{1,31}$/;
const PRIV_DER_PREFIX = Buffer.from('302e020100300506032b657004220420', 'hex');

const sha256 = (buf) => createHash('sha256').update(buf).digest('hex');

function readKey(v) {
  if (!v) throw new Error('missing --key');
  const raw = (v.startsWith('@') ? readFileSync(v.slice(1), 'utf8') : v).trim();
  if (!/^[0-9a-f]{64}$/i.test(raw)) throw new Error('key must be 64 hex characters');
  return createPrivateKey({
    key: Buffer.concat([PRIV_DER_PREFIX, Buffer.from(raw, 'hex')]),
    format: 'der',
    type: 'pkcs8',
  });
}

function buildPack(dir, id) {
  if (!SAFE_ID.test(id)) throw new Error(`unsafe pack id '${id}'`);
  const meta = JSON.parse(readFileSync(join(dir, 'pack.json'), 'utf8'));
  if (!Number.isInteger(meta.version) || meta.version < 1) throw new Error(`${id}: bad version`);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(meta.from ?? '')) throw new Error(`${id}: from must be yyyy-mm-dd`);
  if (!['free', 'studio'].includes(meta.tier)) throw new Error(`${id}: tier is free or studio`);
  if (!/^#[0-9a-fA-F]{6}$/.test(meta.accent ?? '')) throw new Error(`${id}: accent must be #rrggbb`);
  if (!meta.names?.en) throw new Error(`${id}: names.en is required`);

  const files = [];
  let total = 0;
  for (const name of readdirSync(dir).sort()) {
    const ext = extname(name).toLowerCase();
    const role = basename(name, extname(name));
    if (name === 'pack.json' || !EXTS.includes(ext)) continue;
    if (!ROLES.includes(role)) throw new Error(`${id}: '${name}' is not a role (${ROLES.join(', ')})`);
    if (files.some((f) => f.role === role)) throw new Error(`${id}: two files for '${role}'`);
    const bytes = readFileSync(join(dir, name));
    total += bytes.length;
    files.push({ role, path: `${role}${ext}`, sha256: sha256(bytes), bytes: bytes.length, src: join(dir, name) });
  }
  if (!files.some((f) => f.role === 'rider')) throw new Error(`${id}: a rider file is required`);
  if (total > MAX_PACK_BYTES) throw new Error(`${id}: ${total} bytes, over the ${MAX_PACK_BYTES} budget`);

  return {
    id,
    version: meta.version,
    from: meta.from,
    minAppVersion: meta.minAppVersion ?? 0,
    tier: meta.tier,
    accent: meta.accent,
    names: meta.names,
    defaultFor: meta.defaultFor ?? [],
    bar: meta.bar ?? {},
    category: ['cute', 'linux', 'seasonal'].includes(meta.category) ? meta.category : 'cute',
    files,
  };
}

function main() {
  const [src, out, ...rest] = process.argv.slice(2);
  const keyAt = rest.indexOf('--key');
  if (!src || !out || keyAt < 0) {
    console.error('usage: sign-status.mjs <src> <out> --key @path/to/pack-signing.key');
    process.exit(2);
  }
  const key = readKey(rest[keyAt + 1]);

  const packs = readdirSync(src)
    .filter((n) => statSync(join(src, n)).isDirectory())
    .sort()
    .map((id) => buildPack(join(src, id), id));

  const root = join(out, 'g-launcher', 'status');
  for (const p of packs) {
    const dest = join(root, p.id, `v${p.version}`);
    mkdirSync(dest, { recursive: true });
    for (const f of p.files) copyFileSync(f.src, join(dest, f.path));
  }

  const doc = {
    formatVersion: FORMAT_VERSION,
    generatedAt: Math.floor(Date.now() / 1000),
    keyId: KEY_ID,
    packs: packs.map((p) => ({ ...p, files: p.files.map(({ src: _src, ...f }) => f) })),
  };
  const body = Buffer.from(JSON.stringify(doc, null, 2) + '\n', 'utf8');
  mkdirSync(root, { recursive: true });
  writeFileSync(join(root, 'stickers.json'), body);
  // Signed over the exact bytes written, never a re-serialisation.
  writeFileSync(join(root, 'stickers.sig'), sign(null, body, key));
  console.log(`signed ${packs.length} pack(s) into ${root}`);
}

main();
