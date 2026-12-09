'use client';

import { useRouter } from 'next/navigation';
import { useMemo, useState, useTransition } from 'react';

import {
  deleteStatusDraftAction,
  publishStatusPackAction,
  saveStatusDraftAction,
  uploadStatusFileAction,
  withdrawStatusPackAction,
  type StatusResult,
} from '@/app/apps/[app]/status/actions';
import { Segmented, Switch } from '@/components/g-vpn/controls';
import { SoftPanel } from '@/components/studio/ui';
import {
  STATUS_MAX_PACK_BYTES,
  STATUS_ROLES,
  blankStatusPack,
  liveToDraft,
  packBytes,
  type BarStyle,
  type StatusPackDraft,
  type StatusPackLive,
  type StatusRole,
} from '@/lib/g-launcher/status-pack-types';

type Row = { pack: StatusPackDraft; status: 'live' | 'scheduled' | 'draft' };

const DAY = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'long', timeZone: 'UTC' });

/**
 * The pack list and the editor beside it. The preview is a browser sketch of
 * `custom_status_bar.dart` at the phone's size; the phone is the final word.
 */
export function StatusPacks({
  published,
  drafts,
  today,
  blocked,
  cdnBase,
}: {
  published: StatusPackLive[];
  drafts: StatusPackDraft[];
  today: string;
  blocked: string | null;
  cdnBase: string;
}) {
  const router = useRouter();
  const rows: Row[] = useMemo(
    () =>
      [
        ...drafts.map((pack) => ({ pack, status: 'draft' as const })),
        ...published
          .filter((p) => !drafts.some((d) => d.id === p.id))
          .map((p) => ({ pack: liveToDraft(p), status: p.from > today ? ('scheduled' as const) : ('live' as const) })),
      ].sort((a, b) => b.pack.from.localeCompare(a.pack.from)),
    [published, drafts, today],
  );

  const [editing, setEditing] = useState<Row | null>(rows[0] ?? null);
  const [draft, setDraft] = useState<StatusPackDraft>(rows[0]?.pack ?? blankStatusPack());
  const [note, setNote] = useState<{ ok: boolean; message: string } | null>(null);
  const [pending, start] = useTransition();

  const open = (row: Row | null) => {
    setEditing(row);
    setDraft(structuredClone(row?.pack ?? blankStatusPack()));
    setNote(null);
  };
  const setBar = <K extends keyof BarStyle>(key: K, patch: Partial<NonNullable<BarStyle[K]>>) =>
    setDraft((d) => ({ ...d, bar: { ...d.bar, [key]: { ...(d.bar[key] ?? {}), ...patch } } }));
  const setName = (lang: string, value: string) => setDraft((d) => ({ ...d, names: { ...d.names, [lang]: value } }));

  const act = (fn: () => Promise<StatusResult>, after?: () => void) =>
    start(async () => {
      const r = await fn();
      setNote(r.ok ? { ok: true, message: r.message } : { ok: false, message: r.error });
      if (r.ok) {
        after?.();
        router.refresh();
      }
    });

  const upload = (role: StatusRole, file: File) =>
    start(async () => {
      const form = new FormData();
      form.set('id', draft.id);
      form.set('role', role);
      form.set('file', file);
      const r = await uploadStatusFileAction(form);
      if (r.ok) {
        setDraft((d) => ({ ...d, files: { ...d.files, [role]: r.file } }));
        setNote({ ok: true, message: 'File added. Save or publish to keep it.' });
      } else {
        setNote({ ok: false, message: r.error });
      }
    });
  const removeFile = (role: StatusRole) =>
    setDraft((d) => {
      const files = { ...d.files };
      delete files[role];
      return { ...d, files };
    });

  const isLiveRow = editing != null && editing.status !== 'draft';
  const future = draft.from > today;
  const total = packBytes(draft.files);
  const battery = draft.bar.battery ?? {};
  const bg = draft.bar.background ?? {};
  const icons = draft.bar.icons ?? {};
  const clock = draft.bar.clock ?? {};
  const url = (role: StatusRole) => (draft.files[role] ? `${cdnBase}/${draft.files[role]!.key}` : null);

  return (
    <div className="mt-10 grid items-start gap-10 lg:grid-cols-[minmax(0,1fr)_480px]">
      <SoftPanel
        title="Packs"
        flush
        right={
          <button type="button" onClick={() => open(null)} className="text-[14px] font-semibold text-site-accent">
            New pack
          </button>
        }
      >
        {rows.length === 0 && <p className="py-5 text-[14px] text-site-ink-3">No packs yet.</p>}
        {rows.map((row) => {
          const on = editing?.pack.id === row.pack.id && editing.status === row.status;
          const rider = row.pack.files.rider;
          return (
            <button
              key={`${row.status}:${row.pack.id}`}
              type="button"
              onClick={() => open(row)}
              className={`flex w-full items-center gap-4 border-b border-site-line px-3 py-3 text-left transition-colors ${on ? 'rounded-[12px] bg-site-card' : 'hover:bg-site-card/60'}`}
            >
              <span className="flex size-11 shrink-0 items-center justify-center rounded-[10px] bg-black">
                {rider ? (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img src={`${cdnBase}/${rider.key}`} alt="" className="size-8" />
                ) : (
                  <span className="size-3 rounded-full" style={{ background: row.pack.accent }} />
                )}
              </span>
              <span className="flex min-w-0 flex-1 flex-col">
                <span className="text-[15px] text-site-ink">{row.pack.names.en || row.pack.id || 'Untitled'}</span>
                <span className="text-[12px] text-site-ink-3">
                  {row.pack.tier === 'free' ? 'Free' : 'Studio'}
                  {row.pack.defaultFor.length > 0 ? ` · default for ${row.pack.defaultFor.join(', ')}` : ''}
                </span>
              </span>
              <span className="text-[12px] tabular-nums text-site-ink-3">{Math.ceil(packBytes(row.pack.files) / 1024)} KB</span>
              <span className={`w-[72px] text-right text-[12px] font-semibold ${STATUS_TONE[row.status]}`}>{STATUS_LABEL[row.status]}</span>
            </button>
          );
        })}
      </SoftPanel>

      <aside aria-label="Edit pack" className="rounded-[28px] bg-site-card p-7 lg:sticky lg:top-24">
        <div className="flex items-baseline justify-between gap-3">
          <h2 className="font-site-display text-[28px] font-bold text-site-ink">{draft.names.en || 'New pack'}</h2>
          <span className="text-[13px] text-site-ink-3">{editing ? STATUS_LABEL[editing.status] : 'Draft'}</span>
        </div>

        <Preview draft={draft} url={url} />

        <div className="mt-7 flex flex-col gap-6 text-[13px] text-site-ink">
          <div className="grid grid-cols-2 gap-4">
            <Field label="Id">
              <input
                value={draft.id}
                disabled={isLiveRow || draft.version != null}
                onChange={(e) => setDraft({ ...draft, id: e.target.value.trim().toLowerCase() })}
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
                <input value={draft.names[lang] ?? ''} onChange={(e) => setName(lang, e.target.value)} maxLength={32} className={INPUT} />
              </Field>
            ))}
          </div>
          <div className="grid grid-cols-[auto_auto_1fr] items-end gap-4">
            <Field label="Tier">
              <Segmented
                label="Tier"
                value={draft.tier}
                onChange={(tier) => setDraft({ ...draft, tier })}
                options={[
                  { value: 'free', label: 'Free' },
                  { value: 'studio', label: 'Studio' },
                ]}
              />
            </Field>
            <Field label="Shelf">
              <Segmented
                label="Shelf"
                value={draft.category}
                onChange={(category) => setDraft({ ...draft, category })}
                options={[
                  { value: 'cute', label: 'Cute' },
                  { value: 'linux', label: 'Linux' },
                  { value: 'seasonal', label: 'Seasonal' },
                ]}
              />
            </Field>
            <Colour label="Accent" value={draft.accent} onChange={(accent) => setDraft({ ...draft, accent: accent ?? draft.accent })} />
          </div>
          <Field label="Default for these desktops (pack ids, comma separated)">
            <input
              value={draft.defaultFor.join(', ')}
              onChange={(e) => setDraft({ ...draft, defaultFor: e.target.value.split(',').map((s) => s.trim()) })}
              placeholder="kali-2024-theme, terminal"
              className={INPUT}
              spellCheck={false}
            />
          </Field>

          <Section title="Files" right={`${Math.ceil(total / 1024)} of ${STATUS_MAX_PACK_BYTES / 1024} KB`} bad={total > STATUS_MAX_PACK_BYTES}>
            {STATUS_ROLES.map(({ role, label, hint }) => (
              <FileSlot
                key={role}
                label={label}
                hint={hint}
                src={url(role)}
                bytes={draft.files[role]?.bytes}
                disabled={pending || !draft.id}
                onPick={(f) => upload(role, f)}
                onRemove={() => removeFile(role)}
              />
            ))}
          </Section>

          <Section title="Battery">
            <Segmented
              label="Battery style"
              value={battery.style ?? 'pill'}
              onChange={(style) => setBar('battery', { style })}
              options={[
                { value: 'pill', label: 'Pill' },
                { value: 'capsule', label: 'Capsule' },
                { value: 'outline', label: 'Outline' },
                { value: 'segments', label: 'Blocks' },
                { value: 'ascii', label: 'ASCII' },
                { value: 'image', label: 'Picture' },
              ]}
            />
            <Segmented
              label="Percentage"
              value={battery.percent ?? 'inside'}
              onChange={(percent) => setBar('battery', { percent })}
              options={[
                { value: 'inside', label: 'Inside' },
                { value: 'beside', label: 'Beside' },
                { value: 'none', label: 'Hidden' },
              ]}
            />
            <div className="grid grid-cols-2 gap-4">
              <Colour label="Fill" value={battery.fill} placeholder="Accent" onChange={(fill) => setBar('battery', { fill })} />
              <Colour label="Frame" value={battery.frame} placeholder="Icon colour" onChange={(frame) => setBar('battery', { frame })} />
              <Colour label="Low" value={battery.low} placeholder="Red" onChange={(low) => setBar('battery', { low })} />
              <Colour label="Number" value={battery.text} placeholder="Icon colour" onChange={(text) => setBar('battery', { text })} />
            </div>
            {battery.style === 'segments' && (
              <Range label="Blocks" value={battery.segments ?? 5} min={3} max={10} step={1} show={String} onChange={(segments) => setBar('battery', { segments })} />
            )}
          </Section>

          <Section title="Bar background">
            <Segmented
              label="Background"
              value={bg.kind ?? 'none'}
              onChange={(kind) => setBar('background', { kind })}
              options={[
                { value: 'none', label: 'Wallpaper' },
                { value: 'color', label: 'Colour' },
                { value: 'image', label: 'Picture' },
              ]}
            />
            {bg.kind === 'color' && <Colour label="Colour" value={bg.color} placeholder="Black" onChange={(color) => setBar('background', { color })} />}
            {bg.kind === 'image' && (
              <Segmented
                label="Picture fit"
                value={bg.fit ?? 'cover'}
                onChange={(fit) => setBar('background', { fit })}
                options={[
                  { value: 'cover', label: 'Stretch' },
                  { value: 'repeat', label: 'Tile' },
                ]}
              />
            )}
            {bg.kind && bg.kind !== 'none' && (
              <Range label="Strength" value={bg.alpha ?? 1} min={0.1} max={1} step={0.05} show={(v) => `${Math.round(v * 100)}%`} onChange={(alpha) => setBar('background', { alpha })} />
            )}
          </Section>

          <Section title="Icons and clock">
            <Segmented
              label="Icon style"
              value={icons.style ?? 'filled'}
              onChange={(style) => setBar('icons', { style })}
              options={[
                { value: 'filled', label: 'Filled' },
                { value: 'rounded', label: 'Rounded' },
                { value: 'outlined', label: 'Outlined' },
              ]}
            />
            <div className="grid grid-cols-2 gap-4">
              <Colour label="Icons" value={icons.color} placeholder="White" onChange={(color) => setBar('icons', { color })} />
              <Colour label="Clock" value={clock.color} placeholder="White" onChange={(color) => setBar('clock', { color })} />
            </div>
            <div className="grid grid-cols-2 gap-x-6 gap-y-3">
              <div className="flex items-center justify-between gap-3">
                <span>Bold clock</span>
                <Switch checked={Boolean(clock.bold)} onChange={(bold) => setBar('clock', { bold: bold || undefined })} label="Bold clock" />
              </div>
              <div className="flex items-center justify-between gap-3">
                <span>Mono clock</span>
                <Switch checked={Boolean(clock.mono)} onChange={(mono) => setBar('clock', { mono: mono || undefined })} label="Mono clock" />
              </div>
            </div>
          </Section>
        </div>

        {note && <p className={`mt-6 text-[13px] ${note.ok ? 'text-site-ok' : 'text-site-bad'}`}>{note.message}</p>}
        <div className="mt-6 flex flex-wrap items-center gap-3">
          <button
            type="button"
            disabled={pending || blocked != null}
            onClick={() => act(() => publishStatusPackAction(draft), () => setEditing({ pack: draft, status: future ? 'scheduled' : 'live' }))}
            className="h-12 rounded-full bg-site-solid px-6 text-[14px] font-semibold text-site-solid-ink disabled:opacity-50"
          >
            {future ? `Publish for ${DAY.format(new Date(draft.from))}` : 'Publish now'}
          </button>
          <button
            type="button"
            disabled={pending || blocked != null}
            onClick={() => act(() => saveStatusDraftAction(draft), () => setEditing({ pack: draft, status: 'draft' }))}
            className="h-12 rounded-full border border-site-line px-5 text-[14px] text-site-ink disabled:opacity-50"
          >
            Save draft
          </button>
          {editing?.status === 'draft' && (
            <button type="button" disabled={pending} onClick={() => act(() => deleteStatusDraftAction(editing.pack.id), () => open(null))} className="h-12 px-2 text-[14px] text-site-bad">
              Delete draft
            </button>
          )}
          {editing?.status === 'scheduled' && (
            <button
              type="button"
              disabled={pending}
              onClick={() => act(() => withdrawStatusPackAction(editing.pack.id), () => setEditing({ pack: editing.pack, status: 'draft' }))}
              className="h-12 px-2 text-[14px] text-site-bad"
            >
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

function Section({ title, right, bad, children }: { title: string; right?: string; bad?: boolean; children: React.ReactNode }) {
  return (
    <section className="flex flex-col gap-4 border-t border-site-line pt-5">
      <div className="flex items-baseline justify-between">
        <h3 className="text-[11px] font-semibold uppercase tracking-[0.09em] text-site-ink-3">{title}</h3>
        {right && <span className={`text-[12px] tabular-nums ${bad ? 'text-site-bad' : 'text-site-ink-3'}`}>{right}</span>}
      </div>
      {children}
    </section>
  );
}

/** An exact colour, or empty for the phone's default named by [placeholder]. */
function Colour({
  label,
  value,
  placeholder,
  onChange,
}: {
  label: string;
  value: string | undefined;
  placeholder?: string;
  onChange: (next: string | undefined) => void;
}) {
  return (
    <Field label={label}>
      <span className="flex items-center gap-2">
        <input
          type="color"
          value={value ?? '#ffffff'}
          onChange={(e) => onChange(e.target.value)}
          aria-label={label}
          className="size-9 shrink-0 cursor-pointer rounded-[8px] border border-site-line bg-transparent"
        />
        <span className="flex-1 tabular-nums">{value ?? placeholder ?? 'Default'}</span>
        {value && placeholder && (
          <button type="button" onClick={() => onChange(undefined)} className="text-[12px] text-site-ink-3">
            Reset
          </button>
        )}
      </span>
    </Field>
  );
}

function Range({
  label,
  value,
  min,
  max,
  step,
  show,
  onChange,
}: {
  label: string;
  value: number;
  min: number;
  max: number;
  step: number;
  show: (v: number) => string;
  onChange: (v: number) => void;
}) {
  return (
    <label className="flex flex-col gap-1.5">
      <span className="flex justify-between">
        <span>{label}</span>
        <span className="tabular-nums text-site-ink-3">{show(value)}</span>
      </span>
      <input type="range" min={min} max={max} step={step} value={value} onChange={(e) => onChange(Number(e.target.value))} className="accent-site-accent" />
    </label>
  );
}

function FileSlot({
  label,
  hint,
  src,
  bytes,
  disabled,
  onPick,
  onRemove,
}: {
  label: string;
  hint: string;
  src: string | null;
  bytes: number | undefined;
  disabled: boolean;
  onPick: (f: File) => void;
  onRemove: () => void;
}) {
  return (
    <div className="flex items-center gap-3">
      <span className="flex size-10 shrink-0 items-center justify-center rounded-[10px] bg-site-sunk">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        {src && <img src={src} alt="" className="size-8 object-contain" />}
      </span>
      <span className="flex min-w-0 flex-1 flex-col">
        <span>{label}</span>
        <span className="text-[12px] text-site-ink-3">{bytes ? `${(bytes / 1024).toFixed(1)} KB` : hint}</span>
      </span>
      <label className={`cursor-pointer text-[13px] font-semibold text-site-accent ${disabled ? 'pointer-events-none opacity-50' : ''}`}>
        {src ? 'Replace' : 'Add'}
        <input
          type="file"
          accept=".svg,.png,.webp,image/svg+xml,image/png,image/webp"
          className="sr-only"
          disabled={disabled}
          onChange={(e) => {
            const f = e.target.files?.[0];
            if (f) onPick(f);
            e.target.value = '';
          }}
        />
      </label>
      {src && (
        <button type="button" onClick={onRemove} className="text-[13px] text-site-ink-3">
          Remove
        </button>
      )}
    </div>
  );
}

// ─── preview ───────────────────────────────────────────────────────────────

/** Sample state for the preview: a phone at 64% on Wi-Fi at 23:35. */
const LEVEL = 64;
const STICKER = 24;

/** A browser sketch of the bar at phone size, doubled for legibility. */
function Preview({ draft, url }: { draft: StatusPackDraft; url: (role: StatusRole) => string | null }) {
  const b = draft.bar;
  const battery = b.battery ?? {};
  const ink = b.icons?.color ?? '#ffffff';
  const fill = battery.fill ?? draft.accent;
  const frame = battery.frame ?? ink;
  const text = battery.text ?? ink;
  const style = battery.style === 'image' && !url('battery') ? 'pill' : (battery.style ?? 'pill');
  const bgImage = b.background?.kind === 'image' ? url('background') : null;
  const background =
    b.background?.kind === 'color' && b.background.color
      ? hexAlpha(b.background.color, b.background.alpha ?? 1)
      : 'transparent';

  return (
    <div className="mt-6 overflow-hidden rounded-[20px] bg-[linear-gradient(160deg,#3a2a4a,#141018)] py-8">
      <div className="origin-left scale-[1.35] px-4" style={{ width: `${100 / 1.35}%` }}>
        <div className="relative flex h-[44px] items-end gap-2 px-4 pb-1" style={{ background }}>
          {bgImage && (
            <div
              className="absolute inset-0"
              style={{
                backgroundImage: `url(${bgImage})`,
                backgroundSize: b.background?.fit === 'repeat' ? 'auto 100%' : 'cover',
                backgroundRepeat: b.background?.fit === 'repeat' ? 'repeat-x' : 'no-repeat',
                opacity: b.background?.alpha ?? 1,
              }}
            />
          )}
          <span
            className="relative mb-[2px] text-[14px] leading-none"
            style={{ color: b.clock?.color ?? '#fff', fontWeight: b.clock?.bold ? 800 : 600, fontFamily: b.clock?.mono ? 'ui-monospace, monospace' : undefined }}
          >
            23:35
          </span>
          {url('buddy') && (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={url('buddy')!} alt="" className="relative" style={{ width: STICKER * 1.1, height: STICKER * 1.1 }} />
          )}
          <span className="flex-1" />
          {url('wifi') ? (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={url('wifi')!} alt="" className="relative mb-[2px] size-[15px]" />
          ) : (
            <svg width="15" height="12" viewBox="0 0 16 13" aria-hidden="true" className="relative mb-[3px]">
              <path d="M8 12.5l2.2-2.6a3.2 3.2 0 0 0-4.4 0z M1 5a10 10 0 0 1 14 0l-1.6 1.9a7.5 7.5 0 0 0-10.8 0z M3.4 7.9a6.6 6.6 0 0 1 9.2 0L11 9.8a4.2 4.2 0 0 0-6 0z" fill={ink} />
            </svg>
          )}
          {battery.percent === 'beside' && style !== 'ascii' && (
            <span className="relative mb-[3px] text-[12px] font-extrabold leading-none" style={{ color: text }}>
              {LEVEL}%
            </span>
          )}
          <span className="relative mb-[1px] flex items-center">
            {url('rider') && (
              // eslint-disable-next-line @next/next/no-img-element
              <img
                src={url('rider')!}
                alt=""
                className="absolute"
                style={{ width: STICKER, height: STICKER, left: style === 'ascii' ? 8 : (34 - STICKER) / 2, bottom: 12 }}
              />
            )}
            <BatteryShape style={style} fill={fill} frame={frame} text={text} percent={battery.percent ?? 'inside'} segments={battery.segments ?? 5} image={url('battery')} inset={battery.inset} />
          </span>
        </div>
      </div>
    </div>
  );
}

function BatteryShape({
  style,
  fill,
  frame,
  text,
  percent,
  segments,
  image,
  inset,
}: {
  style: string;
  fill: string;
  frame: string;
  text: string;
  percent: string;
  segments: number;
  image: string | null;
  inset?: [number, number, number, number];
}) {
  if (style === 'ascii') {
    const full = Math.round((LEVEL / 100) * 8);
    return (
      <span className="font-mono text-[12px] font-bold" style={{ color: fill }}>
        [{'#'.repeat(full)}
        {'-'.repeat(8 - full)}] {LEVEL}%
      </span>
    );
  }
  const label = percent === 'inside' && (
    <span className="absolute inset-0 flex items-center justify-center text-[10px] font-extrabold" style={{ color: text }}>
      {LEVEL}
    </span>
  );
  if (style === 'image' && image) {
    const [l, t, r, bt] = inset ?? [0.08, 0.2, 0.14, 0.2];
    return (
      <span className="relative block h-4 w-[34px]">
        <span className="absolute" style={{ left: `${l * 100}%`, top: `${t * 100}%`, bottom: `${bt * 100}%`, width: `${(1 - l - r) * LEVEL}%`, background: fill }} />
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={image} alt="" className="absolute inset-0 size-full" />
        {label}
      </span>
    );
  }
  const radius = style === 'capsule' ? 8 : style === 'segments' ? 4 : 6;
  return (
    <span className="flex items-center">
      <span
        className="relative flex h-4 w-[34px] gap-[1.5px] p-[2px]"
        style={{ border: `${style === 'outline' ? 1.2 : 1.5}px solid ${frame}`, borderRadius: radius }}
      >
        {style === 'segments' ? (
          Array.from({ length: segments }, (_, i) => (
            <span key={i} className="flex-1 rounded-[1.5px]" style={{ background: (i + 0.5) / segments <= LEVEL / 100 ? fill : 'transparent' }} />
          ))
        ) : (
          <span
            className="self-center"
            style={{ width: `${LEVEL}%`, height: style === 'outline' ? '70%' : '100%', background: fill, borderRadius: style === 'capsule' ? 8 : 3 }}
          />
        )}
        {label}
      </span>
      <span className="h-[6px] w-[3px] rounded-r-[2px]" style={{ background: frame }} />
    </span>
  );
}

function hexAlpha(hex: string, alpha: number): string {
  const a = Math.round(Math.min(1, Math.max(0, alpha)) * 255)
    .toString(16)
    .padStart(2, '0');
  return `${hex}${a}`;
}
