import 'server-only';

import { getObject, putObject } from '@/lib/core/r2';
import { packKeyId } from '@/lib/core/publish-core';
import { assertTrustedKey, signBytes } from '@/lib/core/sign';

import {
  BUILT_IN_STYLE_IDS,
  DROP_ID,
  type StyleDrop,
  type StyleRecipe,
} from './style-drop-types';

/**
 * Monthly Studio style drops, published to the CDN as one signed document.
 *
 * `g-launcher/studio/styles.json` + `styles.sig` hold every published drop,
 * live or scheduled; phones verify it with the pack key and show a drop from
 * its `from` day (StudioDrops.kt). Drafts sit beside it in `drafts.json`,
 * unsigned and never read by phones.
 *
 * A separate document rather than an index entry because the pack index
 * rejects itself whole on an unknown pack type, which would blank the store on
 * every phone older than the build that reads drops.
 */

const DIR = 'g-launcher/studio';
const DOC = `${DIR}/styles.json`;
const SIG = `${DIR}/styles.sig`;
const DRAFTS = `${DIR}/drafts.json`;
const FORMAT_VERSION = 1;

/** First build that reads drops (6.3.0+58). Older phones ignore the file. */
export const DROPS_MIN_APP_VERSION = 58;

export interface DropsState {
  published: StyleDrop[];
  drafts: StyleDrop[];
  generatedAt: number | null;
  /** Set when the live file exists but could not be read: publishing is refused. */
  error: string | null;
}

interface LiveDoc {
  formatVersion: number;
  generatedAt: number;
  keyId: string;
  styles: StyleDrop[];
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
export async function readDrops(): Promise<DropsState> {
  const [live, drafts] = await Promise.all([readJson<LiveDoc>(DOC), readJson<StyleDrop[]>(DRAFTS)]);
  return {
    published: live.value?.styles ?? [],
    drafts: Array.isArray(drafts.value) ? drafts.value : [],
    generatedAt: live.value?.generatedAt ?? null,
    error: live.error ?? drafts.error,
  };
}

/** Why [drop] cannot be saved, or null. Mirrors StudioDrops.parseDrop. */
export function dropProblem(drop: StyleDrop, taken: Iterable<string>): string | null {
  if (!DROP_ID.test(drop.id)) return 'The id is 2 to 32 letters or digits, starting with a lowercase letter.';
  if (BUILT_IN_STYLE_IDS.includes(drop.id)) return `"${drop.id}" is a built in style.`;
  if ([...taken].includes(drop.id)) return `"${drop.id}" is already used by another drop.`;
  if (!/^\d{4}-\d{2}-\d{2}$/.test(drop.from) || Number.isNaN(Date.parse(drop.from))) return 'Pick the day it shows up.';
  const en = drop.names.en?.trim();
  if (!en) return 'An English name is required.';
  for (const v of Object.values(drop.names)) if (v.trim().length > 40) return 'Names are at most 40 characters.';
  return recipeProblem(drop.recipe);
}

const HEX = /^#[0-9a-fA-F]{6}$/;
const INKS = new Set([
  'white', 'softWhite', 'nearBlack', 'black', 'smoke', 'charcoal', 'paper', 'clayGrey', 'terminal', 'phosphor',
  'app', 'appLight', 'appDark', 'appPastel', 'appShift', 'accentLight', 'accentDark',
]);

function recipeProblem(r: StyleRecipe): string | null {
  for (const key of ['plate', 'plateEnd', 'ink', 'outline'] as const) {
    const v = r[key];
    if (v !== undefined && !HEX.test(v) && !INKS.has(v)) return `Unknown colour "${v}" for ${key}.`;
  }
  if (r.plateKind === 'gradient' && !r.plateEnd) return 'A gradient needs an end colour.';
  return null;
}

async function writeDrafts(drafts: StyleDrop[]): Promise<void> {
  await putObject(DRAFTS, Buffer.from(JSON.stringify(drafts, null, 2)), 'application/json');
}

/** Create or replace a draft. Published drops are edited by publishing again. */
export async function saveDraft(drop: StyleDrop): Promise<void> {
  const state = await readDrops();
  if (state.error) throw new Error(state.error);
  const others = [...state.published.map((d) => d.id), ...state.drafts.filter((d) => d.id !== drop.id).map((d) => d.id)];
  const problem = dropProblem(drop, others);
  if (problem) throw new Error(problem);
  await writeDrafts([...state.drafts.filter((d) => d.id !== drop.id), clean(drop)]);
}

export async function deleteDraft(id: string): Promise<void> {
  const state = await readDrops();
  if (state.error) throw new Error(state.error);
  await writeDrafts(state.drafts.filter((d) => d.id !== id));
}

/**
 * Publish [drop]: sign every published drop plus this one and write the pair.
 * Republishing a live id replaces its recipe; phones re-key its icons.
 */
export async function publishDrop(drop: StyleDrop): Promise<number> {
  const state = await readDrops();
  if (state.error) throw new Error(`Refusing to publish: ${state.error}`);
  const others = [...state.published.filter((d) => d.id !== drop.id).map((d) => d.id), ...state.drafts.filter((d) => d.id !== drop.id).map((d) => d.id)];
  const problem = dropProblem(drop, others);
  if (problem) throw new Error(problem);

  const styles = [...state.published.filter((d) => d.id !== drop.id), clean(drop)].sort((a, b) => a.from.localeCompare(b.from));
  const generatedAt = await writeSigned(styles, state.generatedAt);
  await writeDrafts(state.drafts.filter((d) => d.id !== drop.id));
  return generatedAt;
}

/**
 * Take back a drop that has not arrived yet. A drop that is live stays: owners
 * may be wearing it, and pulling it would drop their icons to the distro look.
 */
export async function withdrawDrop(id: string): Promise<void> {
  const state = await readDrops();
  if (state.error) throw new Error(`Refusing to publish: ${state.error}`);
  const drop = state.published.find((d) => d.id === id);
  if (!drop) return;
  if (drop.from <= today()) throw new Error('This drop is live; phones may be wearing it.');
  await writeSigned(state.published.filter((d) => d.id !== id), state.generatedAt);
  await writeDrafts([...state.drafts.filter((d) => d.id !== id), drop]);
}

async function writeSigned(styles: StyleDrop[], previous: number | null): Promise<number> {
  const keyId = packKeyId();
  assertTrustedKey(keyId);
  // Monotonic: phones refuse a document older than the one they hold.
  const generatedAt = Math.max(Math.floor(Date.now() / 1000), (previous ?? 0) + 1);
  const doc: LiveDoc = { formatVersion: FORMAT_VERSION, generatedAt, keyId, styles };
  const bytes = Buffer.from(JSON.stringify(doc));
  // Sign exactly the bytes that are uploaded, then write the document first so
  // a phone never pairs a new signature with an old body for long.
  const sig = signBytes(bytes);
  await putObject(DOC, bytes, 'application/json');
  await putObject(SIG, sig, 'application/octet-stream');
  return generatedAt;
}

/** Only the fields phones read, with empty names dropped. */
function clean(drop: StyleDrop): StyleDrop {
  const names = Object.fromEntries(
    Object.entries(drop.names).map(([k, v]) => [k, v.trim()]).filter(([, v]) => v),
  );
  return {
    id: drop.id,
    from: drop.from,
    minAppVersion: Math.max(drop.minAppVersion ?? 0, DROPS_MIN_APP_VERSION),
    names,
    recipe: drop.recipe,
  };
}

function today(): string {
  return new Date().toISOString().slice(0, 10);
}
