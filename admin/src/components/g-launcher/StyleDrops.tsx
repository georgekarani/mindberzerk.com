'use client';

import { useRouter } from 'next/navigation';
import { useMemo, useState, useTransition } from 'react';

import {
  deleteDropDraftAction,
  publishDropAction,
  saveDropDraftAction,
  withdrawDropAction,
  type DropResult,
} from '@/app/apps/[app]/styles/actions';
import { Segmented, Switch } from '@/components/g-vpn/controls';
import { SoftPanel } from '@/components/studio/ui';
import {
  NAMED_INKS,
  blankDrop,
  type StyleDrop,
  type StyleRecipe,
} from '@/lib/g-launcher/style-drop-types';

type Row = { drop: StyleDrop; status: 'live' | 'scheduled' | 'draft' };

const MONTH = new Intl.DateTimeFormat('en-GB', { month: 'short', year: 'numeric', timeZone: 'UTC' });
const DAY = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'long', timeZone: 'UTC' });

/**
 * The drops list and the editor beside it. The preview is a close browser
 * sketch of StudioRenderer.kt on sample apps; the phone is the final word.
 */
export function StyleDrops({
  published,
  drafts,
  today,
  blocked,
}: {
  published: StyleDrop[];
  drafts: StyleDrop[];
  today: string;
  blocked: string | null;
}) {
  const router = useRouter();
  const rows: Row[] = useMemo(
    () =>
      [
        ...drafts.map((drop) => ({ drop, status: 'draft' as const })),
        ...published.map((drop) => ({ drop, status: drop.from > today ? ('scheduled' as const) : ('live' as const) })),
      ].sort((a, b) => b.drop.from.localeCompare(a.drop.from)),
    [published, drafts, today],
  );

  const [editing, setEditing] = useState<Row | null>(rows[0] ?? null);
  const [draft, setDraft] = useState<StyleDrop>(rows[0]?.drop ?? blankDrop());
  const [note, setNote] = useState<{ ok: boolean; message: string } | null>(null);
  const [pending, start] = useTransition();

  const open = (row: Row | null) => {
    setEditing(row);
    setDraft(structuredClone(row?.drop ?? blankDrop()));
    setNote(null);
  };
  const setRecipe = (patch: Partial<StyleRecipe>) => setDraft((d) => ({ ...d, recipe: { ...d.recipe, ...patch } }));
  const setName = (lang: string, value: string) => setDraft((d) => ({ ...d, names: { ...d.names, [lang]: value } }));

  const act = (fn: () => Promise<DropResult>, after?: () => void) =>
    start(async () => {
      const r = await fn();
      setNote(r.ok ? { ok: true, message: r.message } : { ok: false, message: r.error });
      if (r.ok) {
        after?.();
        router.refresh();
      }
    });

  const isPublished = editing != null && editing.status !== 'draft';
  const future = draft.from > today;
  const r = draft.recipe;

  return (
    <div className="mt-10 grid items-start gap-10 lg:grid-cols-[minmax(0,1fr)_460px]">
      <div className="flex flex-col gap-10">
        <SoftPanel title="Drops" flush right={<button type="button" onClick={() => open(null)} className="text-[14px] font-semibold text-site-accent">New drop</button>}>
          {rows.length === 0 && <p className="py-5 text-[14px] text-site-ink-3">No drops yet.</p>}
          {rows.map((row) => {
            const on = editing?.drop.id === row.drop.id && editing.status === row.status;
            return (
              <button
                key={`${row.status}:${row.drop.id}`}
                type="button"
                onClick={() => open(row)}
                className={`flex w-full items-center gap-4 border-b border-site-line px-3 py-4 text-left transition-colors ${on ? 'rounded-[12px] bg-site-card' : 'hover:bg-site-card/60'}`}
              >
                <span className="w-[88px] shrink-0 text-[13px] text-site-ink-3">{MONTH.format(new Date(row.drop.from))}</span>
                <span className="flex shrink-0 gap-1.5" aria-hidden="true">
                  {SAMPLE_APPS.slice(0, 3).map((a) => (
                    <span key={a.colour} className="size-[18px] rounded-[6px]" style={{ background: plateBackground(row.drop.recipe, a.colour) }} />
                  ))}
                </span>
                <span className="min-w-0 flex-1 text-[15px] text-site-ink">{row.drop.names.en || row.drop.id || 'Untitled'}</span>
                <span className={`text-[12px] font-semibold ${STATUS_TONE[row.status]}`}>{STATUS_LABEL[row.status]}</span>
              </button>
            );
          })}
        </SoftPanel>
      </div>

      <aside aria-label="Edit drop" className="rounded-[28px] bg-site-card p-7 lg:sticky lg:top-24">
        <div className="flex items-baseline justify-between gap-3">
          <h2 className="font-site-display text-[28px] font-bold text-site-ink">{draft.names.en || 'New drop'}</h2>
          <span className="text-[13px] text-site-ink-3">{editing ? STATUS_LABEL[editing.status] : 'Draft'}</span>
        </div>

        <Preview recipe={r} />

        <div className="mt-7 flex flex-col gap-5 text-[13px] text-site-ink">
          <div className="grid grid-cols-2 gap-4">
            <Field label="Id">
              <input
                value={draft.id}
                disabled={isPublished}
                onChange={(e) => setDraft({ ...draft, id: e.target.value.trim() })}
                className={INPUT}
                spellCheck={false}
              />
            </Field>
            <Field label="Shows up on">
              <input type="date" value={draft.from} onChange={(e) => setDraft({ ...draft, from: e.target.value })} className={INPUT} />
            </Field>
          </div>
          <div className="grid grid-cols-3 gap-4">
            {(['en', 'es', 'pt'] as const).map((lang) => (
              <Field key={lang} label={LANGS[lang]}>
                <input value={draft.names[lang] ?? ''} onChange={(e) => setName(lang, e.target.value)} maxLength={40} className={INPUT} />
              </Field>
            ))}
          </div>

          <Field label="Shape">
            <Segmented
              label="Shape"
              value={r.shape ?? 'inherit'}
              onChange={(shape) => setRecipe({ shape })}
              options={[
                { value: 'inherit', label: 'Distro shape' },
                { value: 'square', label: 'Square' },
                { value: 'pill', label: 'Pill' },
                { value: 'blob', label: 'Blob' },
              ]}
            />
          </Field>
          <Field label="Plate">
            <Segmented
              label="Plate"
              value={r.plateKind ?? 'solid'}
              onChange={(plateKind) => setRecipe({ plateKind, plateEnd: plateKind === 'gradient' ? (r.plateEnd ?? 'appShift') : undefined })}
              options={[
                { value: 'none', label: 'None' },
                { value: 'solid', label: 'Solid' },
                { value: 'gradient', label: 'Gradient' },
              ]}
            />
          </Field>
          <div className="grid grid-cols-2 gap-4">
            {r.plateKind !== 'none' && <ColourPick label="Plate colour" value={r.plate ?? 'app'} onChange={(plate) => setRecipe({ plate })} />}
            {r.plateKind === 'gradient' && <ColourPick label="Gradient end" value={r.plateEnd ?? 'appShift'} onChange={(plateEnd) => setRecipe({ plateEnd })} />}
            <ColourPick label="Glyph" value={r.ink ?? 'white'} onChange={(ink) => setRecipe({ ink })} />
            <ColourPick label="Outline" value={r.outline ?? ''} allowNone onChange={(outline) => setRecipe({ outline: outline || undefined, outlineWidth: outline ? (r.outlineWidth || 0.02) : undefined })} />
          </div>

          <div className="grid grid-cols-2 gap-x-6 gap-y-4">
            {SLIDERS.filter((s) => s.key !== 'outlineWidth' || r.outline).map((s) => (
              <label key={s.key} className="flex flex-col gap-1.5">
                <span className="flex justify-between">
                  <span>{s.label}</span>
                  <span className="text-site-ink-3 tabular-nums">{s.show(Number(r[s.key] ?? s.base))}</span>
                </span>
                <input
                  type="range"
                  min={s.min}
                  max={s.max}
                  step={s.step}
                  value={Number(r[s.key] ?? s.base)}
                  onChange={(e) => setRecipe({ [s.key]: Number(e.target.value) })}
                  className="accent-site-accent"
                />
              </label>
            ))}
          </div>

          <div className="grid grid-cols-2 gap-x-6 gap-y-3">
            {TOGGLES.map((t) => (
              <div key={t.key} className="flex items-center justify-between gap-3">
                <span>{t.label}</span>
                <Switch checked={Boolean(r[t.key])} onChange={(on) => setRecipe({ [t.key]: on || undefined })} label={t.label} />
              </div>
            ))}
          </div>
        </div>

        {note && <p className={`mt-6 text-[13px] ${note.ok ? 'text-site-ok' : 'text-site-bad'}`}>{note.message}</p>}

        <div className="mt-6 flex flex-wrap items-center gap-3">
          <button
            type="button"
            disabled={pending || blocked != null}
            onClick={() => act(() => publishDropAction(draft), () => setEditing({ drop: draft, status: future ? 'scheduled' : 'live' }))}
            className="h-12 rounded-full bg-site-solid px-6 text-[14px] font-semibold text-site-solid-ink disabled:opacity-50"
          >
            {future ? `Publish for ${DAY.format(new Date(draft.from))}` : 'Publish now'}
          </button>
          {!isPublished && (
            <button
              type="button"
              disabled={pending || blocked != null}
              onClick={() => act(() => saveDropDraftAction(draft), () => setEditing({ drop: draft, status: 'draft' }))}
              className="h-12 rounded-full border border-site-line px-5 text-[14px] text-site-ink disabled:opacity-50"
            >
              Save draft
            </button>
          )}
          {editing?.status === 'draft' && (
            <button type="button" disabled={pending} onClick={() => act(() => deleteDropDraftAction(editing.drop.id), () => open(null))} className="h-12 px-2 text-[14px] text-site-bad">
              Delete draft
            </button>
          )}
          {editing?.status === 'scheduled' && (
            <button type="button" disabled={pending} onClick={() => act(() => withdrawDropAction(editing.drop.id), () => setEditing({ drop: editing.drop, status: 'draft' }))} className="h-12 px-2 text-[14px] text-site-bad">
              Withdraw
            </button>
          )}
        </div>
      </aside>
    </div>
  );
}

// ─── editor parts ──────────────────────────────────────────────────────────

const INPUT =
  'mt-1.5 w-full border-0 border-b border-site-line bg-transparent py-2 text-[14px] text-site-ink outline-none focus:border-site-accent disabled:text-site-ink-3';

const LANGS = { en: 'English', es: 'Spanish', pt: 'Portuguese' };
const STATUS_LABEL = { live: 'Live', scheduled: 'Scheduled', draft: 'Draft' };
const STATUS_TONE = { live: 'text-site-ok', scheduled: 'text-site-info', draft: 'text-site-ink-3' };

function Field({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <label className="flex flex-col text-[12px] text-site-ink-3">
      {label}
      <span className="mt-1.5 text-site-ink">{children}</span>
    </label>
  );
}

/** A named ink or an exact colour; with [allowNone], an empty value means none. */
function ColourPick({
  label,
  value,
  onChange,
  allowNone,
}: {
  label: string;
  value: string;
  onChange: (next: string) => void;
  allowNone?: boolean;
}) {
  const custom = value.startsWith('#');
  return (
    <Field label={label}>
      <span className="flex items-center gap-2">
        <select
          value={custom ? 'custom' : value}
          onChange={(e) => onChange(e.target.value === 'custom' ? '#8e5cf7' : e.target.value)}
          className={`${INPUT} mt-0 flex-1`}
        >
          {allowNone && <option value="">None</option>}
          {NAMED_INKS.map((i) => (
            <option key={i.value} value={i.value}>
              {i.label}
            </option>
          ))}
          <option value="custom">Exact colour</option>
        </select>
        {custom && (
          <input
            type="color"
            value={value}
            onChange={(e) => onChange(e.target.value)}
            aria-label={`${label}, exact colour`}
            className="size-9 shrink-0 cursor-pointer rounded-[8px] border border-site-line bg-transparent"
          />
        )}
      </span>
    </Field>
  );
}

type NumKey = 'plateAlpha' | 'rim' | 'gloss' | 'innerShade' | 'glow' | 'dropShadow' | 'tilt' | 'inset' | 'border' | 'strokeScale' | 'outlineWidth';
type BoolKey = 'neon' | 'emboss' | 'bevel' | 'glyphShadow' | 'scanlines';

const pct = (v: number) => `${Math.round(v * 100)}%`;

/** Ranges match the clamps in StudioDrops.parseRecipe. */
const SLIDERS: { key: NumKey; label: string; min: number; max: number; step: number; base: number; show: (v: number) => string }[] = [
  { key: 'plateAlpha', label: 'Plate strength', min: 0, max: 1, step: 0.01, base: 1, show: pct },
  { key: 'rim', label: 'Rim', min: 0, max: 1, step: 0.01, base: 0, show: pct },
  { key: 'gloss', label: 'Gloss', min: 0, max: 1, step: 0.01, base: 0, show: pct },
  { key: 'innerShade', label: 'Inner shade', min: 0, max: 1, step: 0.01, base: 0, show: pct },
  { key: 'glow', label: 'Glyph glow', min: 0, max: 0.15, step: 0.005, base: 0, show: (v) => pct(v / 0.15) },
  { key: 'dropShadow', label: 'Shadow', min: 0, max: 1, step: 0.01, base: 0, show: pct },
  { key: 'border', label: 'White border', min: 0, max: 0.12, step: 0.005, base: 0, show: (v) => pct(v / 0.12) },
  { key: 'tilt', label: 'Tilt', min: 0, max: 10, step: 0.5, base: 0, show: (v) => `${v}°` },
  { key: 'inset', label: 'Size', min: 0.7, max: 1, step: 0.01, base: 1, show: pct },
  { key: 'strokeScale', label: 'Line weight', min: 0.6, max: 1.8, step: 0.05, base: 1, show: (v) => `${v.toFixed(2)}×` },
  { key: 'outlineWidth', label: 'Outline width', min: 0, max: 0.06, step: 0.005, base: 0, show: (v) => pct(v / 0.06) },
];

const TOGGLES: { key: BoolKey; label: string }[] = [
  { key: 'neon', label: 'Neon tube' },
  { key: 'emboss', label: 'Emboss' },
  { key: 'bevel', label: 'Bevel' },
  { key: 'glyphShadow', label: 'Glyph shadow' },
  { key: 'scanlines', label: 'Scanlines' },
];

// ─── preview ───────────────────────────────────────────────────────────────

/** Sample apps: brand colours with line glyphs, as a line pack would draw them. */
const SAMPLE_APPS = [
  { colour: '#25D366', d: 'M21 12a8 8 0 0 1-11.6 7.1L4 20l1-4.6A8 8 0 1 1 21 12z' },
  { colour: '#EA4335', d: 'M4 6h16v12H4zM4 7l8 6 8-6' },
  { colour: '#FF0033', d: 'M8 5v14l11-7z' },
  { colour: '#E1306C', d: 'M4 8h4l2-3h4l2 3h4v11H4zM12 17a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z' },
  { colour: '#1DB954', d: 'M9 18V6l11-2v12M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM20 16a3 3 0 1 1-6 0 3 3 0 0 1 6 0z' },
  { colour: '#4285F4', d: 'M12 21s-7-6.5-7-12a7 7 0 0 1 14 0c0 5.5-7 12-7 12zM12 11.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z' },
  { colour: '#2AABEE', d: 'M21 4 3 11l6 2 2 6 3-4 5 4z' },
  { colour: '#FBBC04', d: 'M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z' },
];

/** The distro accent the preview assumes: Ubuntu's orange. */
const ACCENT = '#E95420';
const SIZE = 60;

function Preview({ recipe }: { recipe: StyleRecipe }) {
  return (
    <div className="mt-6 grid grid-cols-4 justify-items-center gap-6 rounded-[20px] bg-[linear-gradient(160deg,#2b3a55,#121826)] px-5 py-7">
      {SAMPLE_APPS.map((a, i) => (
        <PreviewIcon key={a.colour} recipe={recipe} colour={a.colour} d={a.d} odd={i % 2 === 1} />
      ))}
    </div>
  );
}

function PreviewIcon({ recipe: r, colour, d, odd }: { recipe: StyleRecipe; colour: string; d: string; odd: boolean }) {
  const ink = resolve(r.ink ?? 'white', colour);
  const width = r.shape === 'pill' ? SIZE * 0.72 : SIZE;
  const shadows: string[] = [];
  if (r.border) shadows.push(`0 0 0 ${Math.round(r.border * SIZE)}px #fff`);
  if (r.dropShadow) shadows.push(`0 ${SIZE * 0.035}px ${SIZE * 0.12}px rgba(0,0,0,${r.dropShadow})`);
  if (r.emboss) shadows.push(`${SIZE * 0.04}px ${SIZE * 0.04}px ${SIZE * 0.08}px rgba(0,0,0,.35)`, `${-SIZE * 0.03}px ${-SIZE * 0.03}px ${SIZE * 0.08}px rgba(255,255,255,.45)`);
  if (r.rim) shadows.push(`inset 0 0 0 ${Math.max(1, SIZE * 0.022)}px rgba(255,255,255,${r.rim})`);
  if (r.neon) shadows.push(`0 0 ${SIZE * 0.12}px ${colour}`, `inset 0 0 0 ${SIZE * 0.025}px ${resolve('appLight', colour)}`);
  if (r.outline) shadows.push(`inset 0 0 0 ${Math.max(1, SIZE * (r.outlineWidth ?? 0.02))}px ${resolve(r.outline, colour)}`);
  if (r.bevel) shadows.push(`inset ${SIZE * 0.07}px ${SIZE * 0.07}px 0 -${SIZE * 0.035}px rgba(255,255,255,.35)`, `inset -${SIZE * 0.07}px -${SIZE * 0.07}px 0 -${SIZE * 0.035}px rgba(0,0,0,.35)`);
  const tilt = r.tilt ? (odd ? r.tilt : -r.tilt) : 0;
  const glyph = SIZE * 0.5 * (r.inset ?? 1);

  return (
    <div
      aria-hidden="true"
      style={{
        width: width * (r.inset ?? 1),
        height: SIZE * (r.inset ?? 1),
        borderRadius: RADIUS[r.shape ?? 'inherit'],
        background: plateBackground(r, colour),
        boxShadow: shadows.join(', ') || undefined,
        transform: tilt ? `rotate(${tilt}deg)` : undefined,
      }}
      className="flex items-center justify-center"
    >
      <svg
        width={glyph}
        height={glyph}
        viewBox="0 0 24 24"
        fill="none"
        stroke={ink}
        strokeWidth={1.8 * (r.strokeScale ?? 1)}
        strokeLinecap="round"
        strokeLinejoin="round"
        style={{
          filter: [
            r.glyphShadow ? `drop-shadow(${SIZE * 0.035}px ${SIZE * 0.035}px 0 ${colour})` : '',
            r.glow ? `drop-shadow(0 0 ${SIZE * r.glow}px ${ink})` : '',
          ].join(' ').trim() || undefined,
        }}
      >
        <path d={d} />
      </svg>
    </div>
  );
}

const RADIUS: Record<NonNullable<StyleRecipe['shape']>, string> = {
  inherit: '28%',
  square: '0',
  pill: '999px',
  blob: '48% 52% 46% 54% / 52% 46% 54% 48%',
};

/** CSS layers for the plate, finishes on top, as StudioRenderer paints them. */
function plateBackground(r: StyleRecipe, app: string): string {
  const layers: string[] = [];
  if (r.scanlines) layers.push('repeating-linear-gradient(180deg, rgba(57,255,122,.09) 0 1px, transparent 1px 3px)');
  if (r.gloss) layers.push(`linear-gradient(180deg, rgba(255,255,255,${r.gloss}) 0%, rgba(255,255,255,${r.gloss / 5}) 48%, transparent 50%)`);
  if (r.innerShade) layers.push(`linear-gradient(180deg, rgba(255,255,255,${r.innerShade}), transparent 45%, rgba(0,0,0,${r.innerShade}))`);
  const kind = r.plateKind ?? 'solid';
  const plate = resolve(r.plate ?? 'app', app);
  if (kind === 'solid') {
    const c = withAlpha(plate, r.plateAlpha ?? 1);
    layers.push(`linear-gradient(${c}, ${c})`);
  } else if (kind === 'gradient') {
    layers.push(`linear-gradient(135deg, ${plate}, ${resolve(r.plateEnd ?? r.plate ?? 'app', app)})`);
  }
  return layers.join(', ') || 'transparent';
}

// ─── colour maths, matching StudioRenderer.resolveInk ───────────────────────

function resolve(c: string, app: string): string {
  if (c.startsWith('#')) return c;
  switch (c) {
    case 'white': return '#ffffff';
    case 'softWhite': return '#f2f2f4';
    case 'nearBlack': return '#161616';
    case 'black': return '#07070b';
    case 'smoke': return '#0a0a0e';
    case 'charcoal': return '#0b0b0e';
    case 'paper': return '#fffdf4';
    case 'clayGrey': return '#e6e4ec';
    case 'terminal': return '#031a08';
    case 'phosphor': return '#39ff7a';
    case 'app': return app;
    case 'appLight': return blend(app, '#ffffff', 0.25);
    case 'appDark': return blend(app, '#000000', 0.4);
    case 'appPastel': return blend(app, '#ffffff', 0.62);
    case 'appShift': return hueShift(app);
    case 'accentLight': return blend(ACCENT, '#ffffff', 0.58);
    case 'accentDark': return blend(ACCENT, '#000000', 0.55);
    default: return app;
  }
}

function rgb(hex: string): [number, number, number] {
  const n = parseInt(hex.slice(1), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}

function toHex([r, g, b]: number[]): string {
  return `#${[r, g, b].map((v) => Math.round(Math.max(0, Math.min(255, v))).toString(16).padStart(2, '0')).join('')}`;
}

function blend(a: string, b: string, t: number): string {
  const x = rgb(a);
  const y = rgb(b);
  return toHex(x.map((v, i) => v + (y[i] - v) * t));
}

function withAlpha(hex: string, a: number): string {
  const [r, g, b] = rgb(hex);
  return `rgba(${r}, ${g}, ${b}, ${a})`;
}

/** Hue turned 40 degrees, saturation floored, brightness lifted. */
function hueShift(hex: string): string {
  const [r, g, b] = rgb(hex).map((v) => v / 255);
  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const delta = max - min;
  let h = 0;
  if (delta) h = max === r ? ((g - b) / delta) % 6 : max === g ? (b - r) / delta + 2 : (r - g) / delta + 4;
  h = (h * 60 + 360 + 40) % 360;
  const s = Math.max(max ? delta / max : 0, 0.55);
  const v = Math.min(1, max + 0.12);
  const c = v * s;
  const x = c * (1 - Math.abs(((h / 60) % 2) - 1));
  const m = v - c;
  const [r1, g1, b1] =
    h < 60 ? [c, x, 0] : h < 120 ? [x, c, 0] : h < 180 ? [0, c, x] : h < 240 ? [0, x, c] : h < 300 ? [x, 0, c] : [c, 0, x];
  return toHex([(r1 + m) * 255, (g1 + m) * 255, (b1 + m) * 255]);
}
