/**
 * Status bar pack shapes shared by the panel's server code and its editor.
 * The JSON spelling matches StatusStickers.kt on the phone field for field:
 * a value the phone does not know is dropped there and drawn plainly.
 */

/** Pack ids, as StatusStickers.SAFE_ID. */
export const STATUS_PACK_ID = /^[a-z][a-z0-9-]{1,31}$/;

/** The whole pack's file budget, as StatusStickers.MAX_PACK_BYTES. */
export const STATUS_MAX_PACK_BYTES = 150 * 1024;

/** First build that draws status packs (6.3.0+63). Older phones ignore them. */
export const STATUS_MIN_APP_VERSION = 63;

export const STATUS_FILE_EXTS = ['svg', 'png', 'webp'] as const;
export type StatusFileExt = (typeof STATUS_FILE_EXTS)[number];

/** What a file is for, in the order the editor lists them. */
export const STATUS_ROLES = [
  { role: 'rider', label: 'On the battery', hint: 'Required. The everyday face.' },
  { role: 'happy', label: 'Happy', hint: '80% and up' },
  { role: 'sleepy', label: 'Sleepy', hint: 'Under 20%' },
  { role: 'charging', label: 'Charging', hint: 'While plugged in' },
  { role: 'buddy', label: 'By the clock', hint: 'Beside the time' },
  { role: 'battery', label: 'Battery picture', hint: 'For the Picture battery style' },
  { role: 'background', label: 'Bar background', hint: 'For a picture background' },
  { role: 'wifi', label: 'Wi-Fi icon', hint: 'Replaces the glyph' },
  { role: 'cell', label: 'Mobile icon', hint: 'Replaces the glyph' },
  { role: 'mute', label: 'Mute icon', hint: 'Replaces the glyph' },
] as const;
export type StatusRole = (typeof STATUS_ROLES)[number]['role'];

export interface StatusFile {
  path: string;
  sha256: string;
  bytes: number;
}

/** A file as the editor holds it: where it sits in the bucket now. */
export interface StatusFileRef extends StatusFile {
  /** R2 key of the bytes, a draft upload or the live version's copy. */
  key: string;
}

export interface BarStyle {
  background?: { kind?: 'none' | 'color' | 'image'; color?: string; alpha?: number; fit?: 'cover' | 'repeat' };
  battery?: {
    style?: 'pill' | 'outline' | 'segments' | 'capsule' | 'ascii' | 'image';
    frame?: string;
    fill?: string;
    low?: string;
    text?: string;
    percent?: 'inside' | 'beside' | 'none';
    segments?: number;
    inset?: [number, number, number, number];
  };
  icons?: { style?: 'filled' | 'rounded' | 'outlined'; color?: string };
  clock?: { color?: string; bold?: boolean; mono?: boolean };
}

/** The picker's shelves on the phone. */
export const STATUS_CATEGORIES = ['cute', 'linux', 'seasonal'] as const;
export type StatusCategory = (typeof STATUS_CATEGORIES)[number];

/** A stored category, or `cute` for packs published before shelves existed. */
export function statusCategory(v: unknown): StatusCategory {
  return (STATUS_CATEGORIES as readonly unknown[]).includes(v) ? (v as StatusCategory) : 'cute';
}

/** A pack in the editor and in drafts.json. */
export interface StatusPackDraft {
  id: string;
  from: string;
  tier: 'free' | 'studio';
  accent: string;
  names: Record<string, string>;
  defaultFor: string[];
  category: StatusCategory;
  bar: BarStyle;
  files: Partial<Record<StatusRole, StatusFileRef>>;
  /** The live version this draft was opened from, if any. */
  version?: number;
}

/** A pack as phones read it in stickers.json. */
export interface StatusPackLive {
  id: string;
  version: number;
  from: string;
  minAppVersion: number;
  tier: 'free' | 'studio';
  accent: string;
  names: Record<string, string>;
  defaultFor: string[];
  category: StatusCategory;
  bar: BarStyle;
  files: (StatusFile & { role: StatusRole })[];
}

export function blankStatusPack(): StatusPackDraft {
  return {
    id: '',
    from: new Date().toISOString().slice(0, 10),
    tier: 'free',
    accent: '#3DDC84',
    names: { en: '' },
    defaultFor: [],
    category: 'cute',
    bar: { battery: { style: 'pill' } },
    files: {},
  };
}

/** Total bytes of a pack's files. */
export function packBytes(files: Partial<Record<StatusRole, StatusFile>>): number {
  return Object.values(files).reduce((n, f) => n + (f?.bytes ?? 0), 0);
}

/** Where pack files live in the bucket. */
export const STATUS_DIR = 'g-launcher/status';

/** A published pack as an editable draft, its files pointing at the live copies. */
export function liveToDraft(p: StatusPackLive): StatusPackDraft {
  const files: Partial<Record<StatusRole, StatusFileRef>> = {};
  for (const f of p.files) {
    files[f.role] = { path: f.path, sha256: f.sha256, bytes: f.bytes, key: `${STATUS_DIR}/${p.id}/v${p.version}/${f.path}` };
  }
  return {
    id: p.id,
    from: p.from,
    tier: p.tier,
    accent: p.accent,
    names: p.names,
    defaultFor: p.defaultFor,
    category: statusCategory(p.category),
    bar: p.bar ?? {},
    files,
    version: p.version,
  };
}

/** Every icon set and battery shape the phone draws, for the Studio switches. */
export const STATUS_ICON_SETS = [
  { id: 'android', label: 'Android' },
  { id: 'ios', label: 'iOS' },
  { id: 'hyperos', label: 'HyperOS' },
] as const;

export const STATUS_BATTERY_SHAPES = [
  { id: 'phone', label: 'Match my phone' },
  { id: 'ios', label: 'iOS' },
  { id: 'ring', label: 'Ring' },
] as const;

/** Which of them need Studio. Carried in the signed list as `studio`. */
export interface StudioStyles {
  iconSets: string[];
  batteryShapes: string[];
}

/** What phones assume while the list carries no `studio` block. */
export const DEFAULT_STUDIO_STYLES: StudioStyles = { iconSets: ['hyperos'], batteryShapes: [] };
