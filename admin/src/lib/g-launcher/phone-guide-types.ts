/**
 * Phone guides: the rows a person taps between Android's settings list and
 * G Launcher's switch, per phone family. Shared by the server writer and the
 * editor; the phone re-checks every rule (PhoneGuides.kt).
 */

export const GUIDE_KINDS = ['accessibility', 'notifications'] as const;
export type GuideKind = (typeof GUIDE_KINDS)[number];

export const GUIDE_FAMILIES = ['samsung', 'xiaomi', 'transsion', 'oppo', 'android'] as const;
export type GuideFamily = (typeof GUIDE_FAMILIES)[number];

export const FAMILY_LABEL: Record<GuideFamily, string> = {
  samsung: 'Samsung',
  xiaomi: 'Xiaomi, Redmi, POCO',
  transsion: 'Tecno, Infinix, itel',
  oppo: 'OPPO, realme, OnePlus',
  android: 'Every other phone',
};

export const KIND_LABEL: Record<GuideKind, string> = {
  accessibility: 'Gestures (accessibility)',
  notifications: 'Notification access',
};

export const GUIDE_LANGS = { en: 'English', es: 'Spanish', pt: 'Portuguese' } as const;
export type GuideLang = keyof typeof GUIDE_LANGS;

/** Matches the phone's caps. */
export const GUIDE_MAX_TEXT = 120;
export const GUIDE_MAX_STEPS = 8;
export const GUIDE_ID = /^[a-z][a-z0-9-]{1,31}$/;

export type Texts = Partial<Record<GuideLang, string>> & { en: string };

export interface GuideStep {
  label: Texts;
  /** The row with G Launcher's switch on it. */
  toggle: boolean;
  note?: Texts;
}

export interface PhoneGuide {
  id: string;
  kind: GuideKind;
  family: GuideFamily;
  /** Android API levels, inclusive. 0 and 99 mean open ended. */
  minSdk: number;
  maxSdk: number;
  steps: GuideStep[];
}

/** Human-readable problems with one guide; empty when publishable. */
export function guideProblems(g: PhoneGuide): string[] {
  const out: string[] = [];
  if (!GUIDE_ID.test(g.id)) out.push('Id: lowercase letters, digits and dashes, 2 to 32 long');
  if (g.minSdk > g.maxSdk) out.push('Android range is backwards');
  if (g.steps.length === 0) out.push('Needs at least one step');
  if (g.steps.length > GUIDE_MAX_STEPS) out.push(`At most ${GUIDE_MAX_STEPS} steps`);
  if (!g.steps.some((s) => s.toggle)) out.push('Mark the step with the switch');
  g.steps.forEach((s, i) => {
    if (!s.label.en.trim()) out.push(`Step ${i + 1} has no English label`);
    for (const t of [...Object.values(s.label), ...Object.values(s.note ?? {})]) {
      if ((t ?? '').length > GUIDE_MAX_TEXT) out.push(`Step ${i + 1} is over ${GUIDE_MAX_TEXT} characters`);
    }
  });
  return out;
}

/** Two guides answer the same phone when kind, family and ranges overlap. */
export function overlaps(a: PhoneGuide, b: PhoneGuide): boolean {
  return a.kind === b.kind && a.family === b.family && a.minSdk <= b.maxSdk && b.minSdk <= a.maxSdk;
}
