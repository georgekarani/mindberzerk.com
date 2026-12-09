import 'server-only';

import { getObject, putObject } from '@/lib/core/r2';
import { packKeyId } from '@/lib/core/publish-core';
import { assertTrustedKey, signBytes } from '@/lib/core/sign';

import {
  GUIDE_LANGS,
  guideProblems,
  overlaps,
  type GuideStep,
  type PhoneGuide,
  type Texts,
} from './phone-guide-types';

/**
 * Phone guides, published as one signed list at `g-launcher/guides/guides.json`
 * + `guides.sig`, verified on the phone with the pack key (PhoneGuides.kt).
 * There are no drafts: the editor holds the working copy and Publish signs the
 * whole list, so fixing a word is one save.
 */

const DIR = 'g-launcher/guides';
const DOC = `${DIR}/guides.json`;
const SIG = `${DIR}/guides.sig`;
const FORMAT_VERSION = 1;

interface LiveDoc {
  formatVersion: number;
  generatedAt: number;
  keyId: string;
  guides: PhoneGuide[];
}

export interface PhoneGuidesState {
  guides: PhoneGuide[];
  generatedAt: number | null;
  /** Set when the live file exists but could not be read: publishing is refused. */
  error: string | null;
}

/** Never throws. A missing file is an empty list; an unreadable one is an error. */
export async function readPhoneGuides(): Promise<PhoneGuidesState> {
  try {
    const buf = await getObject(DOC);
    if (!buf) return { guides: [], generatedAt: null, error: null };
    const doc = JSON.parse(buf.toString('utf8')) as LiveDoc;
    return { guides: doc.guides ?? [], generatedAt: doc.generatedAt ?? null, error: null };
  } catch (e) {
    return { guides: [], generatedAt: null, error: `${DOC}: ${(e as Error).message}` };
  }
}

/** Validate, normalise, sign and upload the whole list. Returns generatedAt. */
export async function publishPhoneGuides(input: PhoneGuide[]): Promise<number> {
  const current = await readPhoneGuides();
  if (current.error) throw new Error(`Refusing to overwrite an unreadable list. ${current.error}`);

  const guides = input.map(clean);
  const ids = new Set<string>();
  guides.forEach((g, i) => {
    const problems = guideProblems(g);
    if (problems.length) throw new Error(`${g.id || `Guide ${i + 1}`}: ${problems[0]}`);
    if (ids.has(g.id)) throw new Error(`Two guides are called ${g.id}`);
    ids.add(g.id);
    const clash = guides.slice(0, i).find((o) => overlaps(o, g));
    if (clash) throw new Error(`${g.id} and ${clash.id} cover the same phones`);
  });

  const keyId = packKeyId();
  assertTrustedKey(keyId);
  // Monotonic: phones refuse a list older than the one they hold.
  const generatedAt = Math.max(Math.floor(Date.now() / 1000), (current.generatedAt ?? 0) + 1);
  const doc: LiveDoc = { formatVersion: FORMAT_VERSION, generatedAt, keyId, guides };
  const bytes = Buffer.from(JSON.stringify(doc));
  // Sign exactly the uploaded bytes; the list goes first.
  const sig = signBytes(bytes);
  await putObject(DOC, bytes, 'application/json');
  await putObject(SIG, sig, 'application/octet-stream');
  return generatedAt;
}

function cleanTexts(t: Texts | undefined): Texts | undefined {
  if (!t) return undefined;
  const out: Partial<Texts> = {};
  for (const lang of Object.keys(GUIDE_LANGS) as (keyof Texts)[]) {
    const v = t[lang]?.trim();
    if (v) out[lang] = v;
  }
  return out.en ? (out as Texts) : undefined;
}

function cleanStep(s: GuideStep): GuideStep {
  const note = cleanTexts(s.note);
  return { label: cleanTexts(s.label) ?? { en: '' }, toggle: !!s.toggle, ...(note ? { note } : {}) };
}

function clean(g: PhoneGuide): PhoneGuide {
  const clamp = (n: number, d: number) => (Number.isFinite(n) ? Math.min(99, Math.max(0, Math.round(n))) : d);
  return {
    id: g.id.trim(),
    kind: g.kind,
    family: g.family,
    minSdk: clamp(g.minSdk, 0),
    maxSdk: clamp(g.maxSdk, 99),
    steps: g.steps.map(cleanStep),
  };
}
