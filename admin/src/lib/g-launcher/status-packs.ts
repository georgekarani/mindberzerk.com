import 'server-only';

import { getObject, putObject } from '@/lib/core/r2';
import { packKeyId } from '@/lib/core/publish-core';
import { assertTrustedKey, sha256, signBytes } from '@/lib/core/sign';

import {
  STATUS_FILE_EXTS,
  STATUS_MAX_PACK_BYTES,
  STATUS_MIN_APP_VERSION,
  STATUS_PACK_ID,
  STATUS_ROLES,
  DEFAULT_STUDIO_STYLES,
  STATUS_BATTERY_SHAPES,
  STATUS_ICON_SETS,
  liveToDraft,
  packBytes,
  type StudioStyles,
  type BarStyle,
  type StatusFileExt,
  type StatusFileRef,
  type StatusPackDraft,
  type StatusPackLive,
  type StatusRole,
  statusCategory,
} from './status-pack-types';

/**
 * Status bar sticker packs, published to the CDN as one signed list plus each
 * pack's files.
 *
 * `g-launcher/status/stickers.json` + `stickers.sig` list every published pack
 * with each file's size and SHA-256; phones verify the list with the pack key
 * and download a pack's files only when it is worn (StatusStickers.kt). Files
 * live at `g-launcher/status/<id>/v<version>/<role>.<ext>`, immutable, so a
 * republish is a new version and never rewrites a path an edge has cached.
 *
 * Drafts sit beside it in `drafts.json`, with their uploads at
 * `g-launcher/status/drafts/<id>/<role>-<sha8>.<ext>`: content in the name, so
 * those are immutable too.
 */

const DIR = 'g-launcher/status';
const DOC = `${DIR}/stickers.json`;
const SIG = `${DIR}/stickers.sig`;
const DRAFTS = `${DIR}/drafts.json`;
const FORMAT_VERSION = 1;

const CONTENT_TYPES: Record<StatusFileExt, string> = {
  svg: 'image/svg+xml',
  png: 'image/png',
  webp: 'image/webp',
};

interface LiveDoc {
  formatVersion: number;
  generatedAt: number;
  keyId: string;
  packs: StatusPackLive[];
  studio?: StudioStyles;
}

export interface StatusPacksState {
  published: StatusPackLive[];
  drafts: StatusPackDraft[];
  generatedAt: number | null;
  studio: StudioStyles;
  /** Set when the live file exists but could not be read: publishing is refused. */
  error: string | null;
}

async function readJson<T>(key: string): Promise<{ value: T | null; error: string | null }> {
  try {
    const buf = await getObject(key);
    if (!buf) return { value: null, error: null };
    return { value: JSON.parse(buf.toString('utf8')) as T, error: null };
  } catch (e) {
    return { value: null, error: `${key}: ${(e as Error).message}` };
  }
}

/** Never throws. A missing file is an empty list; an unreadable one is an error. */
export async function readStatusPacks(): Promise<StatusPacksState> {
  const [live, drafts] = await Promise.all([readJson<LiveDoc>(DOC), readJson<StatusPackDraft[]>(DRAFTS)]);
  return {
    published: live.value?.packs ?? [],
    drafts: Array.isArray(drafts.value) ? drafts.value : [],
    generatedAt: live.value?.generatedAt ?? null,
    studio: live.value?.studio ?? DEFAULT_STUDIO_STYLES,
    error: live.error ?? drafts.error,
  };
}

const HEX = /^#[0-9a-fA-F]{6}$/;
const ROLE_SET = new Set<string>(STATUS_ROLES.map((r) => r.role));

/** Why [pack] cannot be saved, or null. Mirrors StatusStickers.parsePack. */
export function statusPackProblem(pack: StatusPackDraft, taken: Iterable<string>): string | null {
  if (!STATUS_PACK_ID.test(pack.id)) return 'The id is 2 to 32 lowercase letters, digits or dashes, starting with a letter.';
  if ([...taken].includes(pack.id)) return `"${pack.id}" is already used by another pack.`;
  if (!/^\d{4}-\d{2}-\d{2}$/.test(pack.from) || Number.isNaN(Date.parse(pack.from))) return 'Pick the day it shows up.';
  if (!HEX.test(pack.accent)) return 'The accent must be an exact colour.';
  if (!pack.names.en?.trim()) return 'An English name is required.';
  for (const v of Object.values(pack.names)) if (v.trim().length > 32) return 'Names are at most 32 characters.';
  if (!pack.files.rider) return 'Add the picture that sits on the battery.';
  for (const role of Object.keys(pack.files)) if (!ROLE_SET.has(role)) return `Unknown file role "${role}".`;
  const total = packBytes(pack.files);
  if (total > STATUS_MAX_PACK_BYTES) {
    return `The pack is ${Math.ceil(total / 1024)} KB; the limit is ${STATUS_MAX_PACK_BYTES / 1024} KB.`;
  }
  const b = pack.bar;
  if (b.battery?.style === 'image' && !pack.files.battery) return 'The Picture battery style needs a battery picture.';
  if (b.background?.kind === 'image' && !pack.files.background) return 'A picture background needs a background file.';
  for (const c of [b.battery?.frame, b.battery?.fill, b.battery?.low, b.battery?.text, b.background?.color, b.icons?.color, b.clock?.color]) {
    if (c !== undefined && !HEX.test(c)) return `Unknown colour "${c}".`;
  }
  return null;
}

/**
 * Store one uploaded file for a draft and return its reference. Sniffs the
 * bytes rather than trusting the name, because the phone decodes by extension.
 */
export async function uploadStatusFile(id: string, role: StatusRole, bytes: Buffer): Promise<StatusFileRef> {
  if (!STATUS_PACK_ID.test(id)) throw new Error('Set a valid id before adding files.');
  if (!ROLE_SET.has(role)) throw new Error(`Unknown file role "${role}".`);
  if (bytes.length === 0) throw new Error('The file is empty.');
  if (bytes.length > STATUS_MAX_PACK_BYTES) throw new Error(`The file is over ${STATUS_MAX_PACK_BYTES / 1024} KB on its own.`);
  const ext = sniff(bytes);
  if (!ext) throw new Error('Use an SVG, PNG or WebP file.');
  const hash = sha256(bytes);
  const key = `${DIR}/drafts/${id}/${role}-${hash.slice(0, 8)}.${ext}`;
  await putObject(key, bytes, CONTENT_TYPES[ext]);
  return { key, path: `${role}.${ext}`, sha256: hash, bytes: bytes.length };
}

function sniff(b: Buffer): StatusFileExt | null {
  if (b.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return 'png';
  if (b.subarray(0, 4).toString('latin1') === 'RIFF' && b.subarray(8, 12).toString('latin1') === 'WEBP') return 'webp';
  const head = b.subarray(0, 512).toString('utf8').trimStart();
  if (/^(<\?xml[^>]*>\s*)?(<!--[\s\S]*?-->\s*)*<svg[\s>]/i.test(head)) return 'svg';
  return null;
}

async function writeDrafts(drafts: StatusPackDraft[]): Promise<void> {
  await putObject(DRAFTS, Buffer.from(JSON.stringify(drafts, null, 2)), 'application/json');
}

/** Create or replace a draft, including one opened from a live pack. */
export async function saveStatusDraft(pack: StatusPackDraft): Promise<void> {
  const state = await readStatusPacks();
  if (state.error) throw new Error(state.error);
  const others = state.drafts.filter((d) => d.id !== pack.id).map((d) => d.id);
  const live = state.published.some((p) => p.id === pack.id);
  if (!live && pack.version != null) throw new Error('This pack is no longer live.');
  const problem = statusPackProblem(pack, live ? others : [...others, ...state.published.map((p) => p.id)]);
  if (problem) throw new Error(problem);
  await writeDrafts([...state.drafts.filter((d) => d.id !== pack.id), cleanDraft(pack)]);
}

export async function deleteStatusDraft(id: string): Promise<void> {
  const state = await readStatusPacks();
  if (state.error) throw new Error(state.error);
  await writeDrafts(state.drafts.filter((d) => d.id !== id));
}

/**
 * Publish [pack] as a new version: copy its files to the versioned path, then
 * sign every published pack plus this one and write the pair.
 */
export async function publishStatusPack(pack: StatusPackDraft): Promise<number> {
  const state = await readStatusPacks();
  if (state.error) throw new Error(`Refusing to publish: ${state.error}`);
  const current = state.published.find((p) => p.id === pack.id);
  const others = [
    ...state.published.filter((p) => p.id !== pack.id).map((p) => p.id),
    ...state.drafts.filter((d) => d.id !== pack.id).map((d) => d.id),
  ];
  const problem = statusPackProblem(pack, others);
  if (problem) throw new Error(problem);

  const version = (current?.version ?? 0) + 1;
  const files: StatusPackLive['files'] = [];
  for (const { role } of STATUS_ROLES) {
    const ref = pack.files[role];
    if (!ref) continue;
    const bytes = await getObject(ref.key);
    // Re-hashed here, so a draft that points at bytes which changed underneath
    // it can never be signed with a stale hash.
    if (!bytes || sha256(bytes) !== ref.sha256 || bytes.length !== ref.bytes) {
      throw new Error(`The ${role} file is missing or changed. Upload it again.`);
    }
    const ext = ref.path.split('.').pop() as StatusFileExt;
    if (!STATUS_FILE_EXTS.includes(ext)) throw new Error(`The ${role} file has an unknown type.`);
    await putObject(`${DIR}/${pack.id}/v${version}/${ref.path}`, bytes, CONTENT_TYPES[ext]);
    files.push({ role, path: ref.path, sha256: ref.sha256, bytes: ref.bytes });
  }

  const live: StatusPackLive = {
    id: pack.id,
    version,
    from: pack.from,
    minAppVersion: STATUS_MIN_APP_VERSION,
    tier: pack.tier,
    accent: pack.accent,
    names: cleanNames(pack.names),
    defaultFor: cleanDefaults(pack.defaultFor),
    category: statusCategory(pack.category),
    bar: cleanBar(pack.bar),
    files,
  };
  const packs = [...state.published.filter((p) => p.id !== pack.id), live].sort((a, b) => a.from.localeCompare(b.from));
  const generatedAt = await writeSigned(packs, state.generatedAt, state.studio);
  await writeDrafts(state.drafts.filter((d) => d.id !== pack.id));
  return generatedAt;
}

/**
 * Take back a pack that has not arrived yet. A live pack stays: phones may be
 * wearing it, and pulling it would drop their bar back to Android's.
 */
export async function withdrawStatusPack(id: string): Promise<void> {
  const state = await readStatusPacks();
  if (state.error) throw new Error(`Refusing to publish: ${state.error}`);
  const pack = state.published.find((p) => p.id === id);
  if (!pack) return;
  if (pack.from <= today()) throw new Error('This pack is live; phones may be wearing it.');
  await writeSigned(state.published.filter((p) => p.id !== id), state.generatedAt, state.studio);
  await writeDrafts([...state.drafts.filter((d) => d.id !== id), liveToDraft(pack)]);
}

/** Mark icon sets and battery shapes Studio or free, and re-sign the list. */
export async function setStudioStyles(next: StudioStyles): Promise<number> {
  const state = await readStatusPacks();
  if (state.error) throw new Error(`Refusing to publish: ${state.error}`);
  const sets = new Set<string>(STATUS_ICON_SETS.map((s) => s.id));
  const shapes = new Set<string>(STATUS_BATTERY_SHAPES.map((s) => s.id));
  const studio: StudioStyles = {
    iconSets: [...new Set(next.iconSets)].filter((id) => sets.has(id)),
    batteryShapes: [...new Set(next.batteryShapes)].filter((id) => shapes.has(id)),
  };
  return writeSigned(state.published, state.generatedAt, studio);
}

async function writeSigned(packs: StatusPackLive[], previous: number | null, studio: StudioStyles): Promise<number> {
  const keyId = packKeyId();
  assertTrustedKey(keyId);
  // Monotonic: phones refuse a list older than the one they hold.
  const generatedAt = Math.max(Math.floor(Date.now() / 1000), (previous ?? 0) + 1);
  const doc: LiveDoc = { formatVersion: FORMAT_VERSION, generatedAt, keyId, packs, studio };
  const bytes = Buffer.from(JSON.stringify(doc));
  // Sign exactly the bytes that are uploaded; the list goes first so a phone
  // never pairs a new signature with an old body for long.
  const sig = signBytes(bytes);
  await putObject(DOC, bytes, 'application/json');
  await putObject(SIG, sig, 'application/octet-stream');
  return generatedAt;
}

function cleanNames(names: Record<string, string>): Record<string, string> {
  return Object.fromEntries(Object.entries(names).map(([k, v]) => [k, v.trim()]).filter(([, v]) => v));
}

function cleanDefaults(ids: string[]): string[] {
  return [...new Set(ids.map((s) => s.trim()).filter((s) => s && s.length <= 64))];
}

/** Drops empty groups so the signed list carries only what was set. */
function cleanBar(bar: BarStyle): BarStyle {
  const out: BarStyle = {};
  for (const key of ['background', 'battery', 'icons', 'clock'] as const) {
    const part = bar[key];
    if (!part) continue;
    const kept = Object.fromEntries(Object.entries(part).filter(([, v]) => v !== undefined && v !== ''));
    if (Object.keys(kept).length > 0) (out as Record<string, unknown>)[key] = kept;
  }
  return out;
}

function cleanDraft(pack: StatusPackDraft): StatusPackDraft {
  return {
    ...pack,
    names: cleanNames(pack.names),
    defaultFor: cleanDefaults(pack.defaultFor),
    category: statusCategory(pack.category),
    bar: cleanBar(pack.bar),
  };
}

function today(): string {
  return new Date().toISOString().slice(0, 10);
}
