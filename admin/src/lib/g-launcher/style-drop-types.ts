/**
 * Style drop shapes shared by the panel's server code and its editor. The
 * JSON spelling matches StudioDrops.kt on the phone field for field.
 */

/** A named ink resolved per icon, or `#rrggbb`. */
export type StyleColor = string;

export interface StyleRecipe {
  plateKind?: 'none' | 'solid' | 'gradient';
  plate?: StyleColor;
  plateEnd?: StyleColor;
  plateAlpha?: number;
  ink?: StyleColor;
  shape?: 'inherit' | 'square' | 'pill' | 'blob';
  rim?: number;
  gloss?: number;
  innerShade?: number;
  emboss?: boolean;
  bevel?: boolean;
  neon?: boolean;
  glow?: number;
  glyphShadow?: boolean;
  scanlines?: boolean;
  pixelGrid?: number;
  border?: number;
  dropShadow?: number;
  tilt?: number;
  inset?: number;
  outline?: StyleColor;
  outlineWidth?: number;
  strokeScale?: number;
}

export interface StyleDrop {
  id: string;
  /** `yyyy-mm-dd`: the day phones show it. */
  from: string;
  minAppVersion?: number;
  /** By language code; `en` required, others fall back to it. */
  names: Record<string, string>;
  recipe: StyleRecipe;
}

export const DROP_ID = /^[a-z][A-Za-z0-9]{1,31}$/;

/** The launch styles in StudioRenderer.kt. A drop may never take one of these ids. */
export const BUILT_IN_STYLE_IDS = [
  'glassLite', 'glass', 'clear', 'tinted', 'dark', 'clay', 'emboss', 'glossy', 'neon', 'grad',
  'pastel', 'you', 'mono', 'amoled', 'shadow', 'pill', 'pixel', 'terminal', 'sticker', 'doodle',
];

/** Named inks the editor offers, in the order a person reaches for them. */
export const NAMED_INKS: { value: string; label: string }[] = [
  { value: 'app', label: 'App colour' },
  { value: 'appLight', label: 'App colour, light' },
  { value: 'appDark', label: 'App colour, dark' },
  { value: 'appPastel', label: 'App colour, pastel' },
  { value: 'appShift', label: 'App colour, shifted' },
  { value: 'accentLight', label: 'Distro accent, light' },
  { value: 'accentDark', label: 'Distro accent, dark' },
  { value: 'white', label: 'White' },
  { value: 'softWhite', label: 'Soft white' },
  { value: 'paper', label: 'Paper' },
  { value: 'clayGrey', label: 'Clay grey' },
  { value: 'nearBlack', label: 'Near black' },
  { value: 'charcoal', label: 'Charcoal' },
  { value: 'smoke', label: 'Smoke' },
  { value: 'black', label: 'Black' },
  { value: 'terminal', label: 'Terminal green, dark' },
  { value: 'phosphor', label: 'Phosphor green' },
];

/** A fresh draft for the first day of next month. */
export function blankDrop(): StyleDrop {
  const now = new Date();
  const next = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() + 1, 1));
  return {
    id: '',
    from: next.toISOString().slice(0, 10),
    names: { en: '', es: '', pt: '' },
    recipe: { plateKind: 'gradient', plate: 'app', plateEnd: 'appShift', ink: 'white', rim: 0.5, gloss: 0.25 },
  };
}
