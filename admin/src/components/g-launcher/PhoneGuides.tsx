'use client';

import { useRouter } from 'next/navigation';
import { useMemo, useState, useTransition } from 'react';

import { publishPhoneGuidesAction } from '@/app/apps/[app]/phone-guides/actions';
import { Segmented, Switch } from '@/components/g-vpn/controls';
import {
  FAMILY_LABEL,
  GUIDE_FAMILIES,
  GUIDE_KINDS,
  GUIDE_LANGS,
  GUIDE_MAX_STEPS,
  GUIDE_MAX_TEXT,
  KIND_LABEL,
  guideProblems,
  overlaps,
  type GuideFamily,
  type GuideKind,
  type GuideLang,
  type GuideStep,
  type PhoneGuide,
  type Texts,
} from '@/lib/g-launcher/phone-guide-types';

/**
 * Editor for the per-phone permission guides. The list on the left is every
 * guide; the right edits one, with a phone-sized preview of what the person
 * reads. Publish signs the whole list.
 */

/** The steps the app ships with, so a new guide starts from known wording. */
function bundledSteps(kind: GuideKind, family: GuideFamily): GuideStep[] {
  if (kind === 'notifications') {
    return [
      { label: { en: 'Allow notification access' }, toggle: true },
      { label: { en: 'Allow' }, toggle: false },
    ];
  }
  const note: Partial<Record<GuideFamily, string>> = {
    transsion: 'Some phones call it “Installed services”.',
    xiaomi: 'On older phones it is under Additional settings, then Accessibility.',
    android: 'Some phones call it “Installed apps” or “Installed services”.',
  };
  return [
    {
      label: { en: family === 'samsung' ? 'Installed apps' : 'Downloaded apps' },
      toggle: false,
      ...(note[family] ? { note: { en: note[family]! } } : {}),
    },
    { label: { en: 'G Launcher gestures' }, toggle: false },
    { label: { en: 'Use G Launcher gestures' }, toggle: true },
    { label: { en: 'Allow' }, toggle: false },
  ];
}

function blankGuide(existing: PhoneGuide[]): PhoneGuide {
  // First family without a gestures guide, so "New" lands somewhere useful.
  const family = GUIDE_FAMILIES.find((f) => !existing.some((g) => g.family === f && g.kind === 'accessibility')) ?? 'android';
  return { id: `${family}-gestures`, kind: 'accessibility', family, minSdk: 0, maxSdk: 99, steps: bundledSteps('accessibility', family) };
}

export function PhoneGuides({ initial, blocked }: { initial: PhoneGuide[]; blocked: string | null }) {
  const router = useRouter();
  const [guides, setGuides] = useState<PhoneGuide[]>(initial);
  const [selected, setSelected] = useState(0);
  const [lang, setLang] = useState<GuideLang>('en');
  const [note, setNote] = useState<{ ok: boolean; message: string } | null>(null);
  const [pending, start] = useTransition();

  const dirty = useMemo(() => JSON.stringify(guides) !== JSON.stringify(initial), [guides, initial]);
  const current = guides[selected];

  const problems = useMemo(
    () =>
      guides.flatMap((g, i) => [
        ...guideProblems(g).map((p) => `${g.id}: ${p}`),
        ...guides.slice(0, i).filter((o) => overlaps(o, g)).map((o) => `${g.id} and ${o.id} cover the same phones`),
      ]),
    [guides],
  );

  const edit = (patch: Partial<PhoneGuide>) =>
    setGuides((all) => all.map((g, i) => (i === selected ? { ...g, ...patch } : g)));

  const editStep = (index: number, patch: Partial<GuideStep>) =>
    edit({ steps: current.steps.map((s, i) => (i === index ? { ...s, ...patch } : s)) });

  const setText = (texts: Texts | undefined, value: string): Texts => ({ ...(texts ?? { en: '' }), [lang]: value });

  const add = () => {
    setGuides((all) => [...all, blankGuide(all)]);
    setSelected(guides.length);
  };

  const remove = () => {
    setGuides((all) => all.filter((_, i) => i !== selected));
    setSelected((s) => Math.max(0, s - 1));
  };

  const publish = () =>
    start(async () => {
      setNote(null);
      const r = await publishPhoneGuidesAction(guides);
      setNote(r.ok ? { ok: true, message: r.message } : { ok: false, message: r.error });
      if (r.ok) router.refresh();
    });

  return (
    <div className="mt-8 grid gap-8 lg:grid-cols-[260px_1fr]">
      {/* Every guide, grouped visually by family. */}
      <nav aria-label="Guides" className="flex flex-col gap-1">
        {guides.map((g, i) => (
          <button
            key={`${g.id}-${i}`}
            type="button"
            onClick={() => setSelected(i)}
            className={`rounded-[10px] px-3 py-2.5 text-left transition-colors ${
              i === selected ? 'bg-site-card shadow-site-soft' : 'hover:bg-site-sunk'
            }`}
          >
            <span className="block text-[13px] font-semibold text-site-ink">{FAMILY_LABEL[g.family]}</span>
            <span className="block text-[12px] text-site-ink-3">
              {KIND_LABEL[g.kind]} · Android {range(g)}
            </span>
          </button>
        ))}
        <button
          type="button"
          onClick={add}
          className="mt-2 rounded-[10px] border border-dashed border-site-line px-3 py-2.5 text-left text-[13px] font-semibold text-site-ink-3 hover:text-site-ink"
        >
          New guide
        </button>
      </nav>

      {current ? (
        <div className="grid gap-10 xl:grid-cols-[1fr_300px]">
          <div className="flex flex-col gap-6">
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label="Id">
                <input
                  value={current.id}
                  onChange={(e) => edit({ id: e.target.value })}
                  className="w-full rounded-[10px] border border-site-line bg-site-card px-3 py-2 text-[13px]"
                />
              </Field>
              <Field label="Phone family">
                <select
                  value={current.family}
                  onChange={(e) => edit({ family: e.target.value as GuideFamily })}
                  className="w-full rounded-[10px] border border-site-line bg-site-card px-3 py-2 text-[13px]"
                >
                  {GUIDE_FAMILIES.map((f) => (
                    <option key={f} value={f}>
                      {FAMILY_LABEL[f]}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label="Permission">
                <Segmented
                  label="Permission"
                  value={current.kind}
                  options={GUIDE_KINDS.map((k) => ({ value: k, label: k === 'accessibility' ? 'Gestures' : 'Notifications' }))}
                  onChange={(kind) => edit({ kind })}
                />
              </Field>
              <Field label="Android API levels (0 to 99 is every phone)">
                <span className="flex items-center gap-2">
                  <NumberBox value={current.minSdk} onChange={(minSdk) => edit({ minSdk })} />
                  <span className="text-site-ink-3">to</span>
                  <NumberBox value={current.maxSdk} onChange={(maxSdk) => edit({ maxSdk })} />
                </span>
              </Field>
            </div>

            <div className="flex items-center justify-between border-t border-site-line pt-5">
              <h3 className="text-[11px] font-semibold uppercase tracking-[0.09em] text-site-ink-3">Steps</h3>
              <Segmented
                label="Language"
                value={lang}
                options={(Object.keys(GUIDE_LANGS) as GuideLang[]).map((l) => ({ value: l, label: GUIDE_LANGS[l] }))}
                onChange={setLang}
              />
            </div>

            <ol className="flex flex-col gap-4">
              {current.steps.map((s, i) => (
                <li key={i} className="flex flex-col gap-2 rounded-[14px] bg-site-sunk p-4">
                  <div className="flex items-center gap-3">
                    <span className="grid h-6 w-6 shrink-0 place-items-center rounded-full bg-site-card text-[12px] font-semibold tabular-nums">
                      {i + 1}
                    </span>
                    <input
                      value={s.label[lang] ?? ''}
                      placeholder={lang === 'en' ? 'The words on the phone, exactly' : s.label.en}
                      maxLength={GUIDE_MAX_TEXT}
                      onChange={(e) => editStep(i, { label: setText(s.label, e.target.value) })}
                      className="flex-1 rounded-[10px] border border-site-line bg-site-card px-3 py-2 text-[13px]"
                    />
                  </div>
                  <input
                    value={s.note?.[lang] ?? ''}
                    placeholder={lang === 'en' ? 'Optional note, for phones that word it differently' : (s.note?.en ?? '')}
                    maxLength={GUIDE_MAX_TEXT}
                    onChange={(e) => editStep(i, { note: setText(s.note, e.target.value) })}
                    className="ml-9 rounded-[10px] border border-site-line bg-site-card px-3 py-2 text-[12px] text-site-ink-2"
                  />
                  <div className="ml-9 flex items-center justify-between text-[12px] text-site-ink-3">
                    <span className="flex items-center gap-2">
                      <Switch
                        label="This step has the switch"
                        checked={s.toggle}
                        onChange={(toggle) =>
                          edit({ steps: current.steps.map((x, j) => ({ ...x, toggle: j === i ? toggle : toggle ? false : x.toggle })) })
                        }
                      />
                      Has the switch
                    </span>
                    <span className="flex gap-3">
                      <button type="button" disabled={i === 0} onClick={() => edit({ steps: move(current.steps, i, -1) })} className="disabled:opacity-30">
                        Up
                      </button>
                      <button
                        type="button"
                        disabled={i === current.steps.length - 1}
                        onClick={() => edit({ steps: move(current.steps, i, 1) })}
                        className="disabled:opacity-30"
                      >
                        Down
                      </button>
                      <button type="button" onClick={() => edit({ steps: current.steps.filter((_, j) => j !== i) })} className="text-site-bad">
                        Remove
                      </button>
                    </span>
                  </div>
                </li>
              ))}
            </ol>

            <div className="flex flex-wrap gap-3 text-[13px] font-semibold">
              <button
                type="button"
                disabled={current.steps.length >= GUIDE_MAX_STEPS}
                onClick={() => edit({ steps: [...current.steps, { label: { en: '' }, toggle: false }] })}
                className="rounded-[10px] border border-site-line px-3 py-2 disabled:opacity-40"
              >
                Add step
              </button>
              <button
                type="button"
                onClick={() => edit({ steps: bundledSteps(current.kind, current.family) })}
                className="rounded-[10px] border border-site-line px-3 py-2"
              >
                Reset to the app’s wording
              </button>
              <button type="button" onClick={remove} className="ml-auto rounded-[10px] px-3 py-2 text-site-bad">
                Delete guide
              </button>
            </div>
          </div>

          <Preview guide={current} lang={lang} />
        </div>
      ) : (
        <p className="text-[13px] text-site-ink-3">
          No guides yet. Every phone uses the steps built into the app until one is published.
        </p>
      )}

      {/* Publish bar: always visible, carries every problem in plain words. */}
      <div className="sticky bottom-4 col-span-full flex flex-wrap items-center gap-4 rounded-[16px] bg-site-card px-5 py-4 shadow-site-soft">
        <span className={`flex-1 text-[13px] ${note && !note.ok ? 'text-site-bad' : problems.length ? 'text-site-bad' : 'text-site-ink-3'}`}>
          {note?.message ?? blocked ?? problems[0] ?? (dirty ? 'Unpublished changes.' : 'Phones have this list.')}
        </span>
        <button
          type="button"
          disabled={pending || !!blocked || problems.length > 0 || !dirty}
          onClick={publish}
          className="rounded-[10px] bg-site-ink px-4 py-2 text-[13px] font-semibold text-site-card disabled:opacity-40"
        >
          {pending ? 'Publishing' : 'Publish'}
        </button>
      </div>
    </div>
  );
}

/** A phone-width rendering of the guide page as the person sees it. */
function Preview({ guide, lang }: { guide: PhoneGuide; lang: GuideLang }) {
  const pick = (t?: Texts) => (t ? (t[lang] ?? t.en) : undefined);
  return (
    <aside aria-label="Preview" className="self-start rounded-[28px] bg-site-ink p-5 text-site-card">
      <p className="text-[18px] font-semibold leading-tight">
        {guide.kind === 'accessibility' ? 'Turn on G Launcher gestures' : 'Turn on notification access'}
      </p>
      <p className="mt-1 text-[12px] opacity-60">
        {guide.steps.length} taps on your {FAMILY_LABEL[guide.family].split(',')[0]}. We bring you back when it is on.
      </p>
      <ol className="mt-5 flex flex-col gap-3">
        {guide.steps.map((s, i) => (
          <li key={i} className="flex gap-3">
            <span className="grid h-6 w-6 shrink-0 place-items-center rounded-full bg-white/15 text-[12px] font-semibold">{i + 1}</span>
            <span className="text-[13px]">
              <span className={s.toggle ? 'font-semibold' : ''}>{pick(s.label) || ' '}</span>
              {s.toggle && <span className="ml-2 inline-block h-3 w-6 rounded-full bg-white/70 align-middle" aria-hidden />}
              {pick(s.note) && <span className="mt-0.5 block text-[11px] opacity-60">{pick(s.note)}</span>}
            </span>
          </li>
        ))}
      </ol>
      <div className="mt-6 rounded-full bg-white py-2.5 text-center text-[13px] font-semibold text-site-ink">Take me there</div>
    </aside>
  );
}

function Field({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <label className="flex flex-col text-[12px] text-site-ink-3">
      {label}
      <span className="mt-1.5 text-site-ink">{children}</span>
    </label>
  );
}

function NumberBox({ value, onChange }: { value: number; onChange: (n: number) => void }) {
  return (
    <input
      type="number"
      min={0}
      max={99}
      value={value}
      onChange={(e) => onChange(Number(e.target.value))}
      className="w-20 rounded-[10px] border border-site-line bg-site-card px-3 py-2 text-[13px] tabular-nums"
    />
  );
}

function range(g: PhoneGuide): string {
  if (g.minSdk <= 0 && g.maxSdk >= 99) return 'all';
  if (g.minSdk <= 0) return `up to ${g.maxSdk}`;
  if (g.maxSdk >= 99) return `${g.minSdk}+`;
  return `${g.minSdk} to ${g.maxSdk}`;
}

function move<T>(list: T[], i: number, by: -1 | 1): T[] {
  const out = [...list];
  [out[i], out[i + by]] = [out[i + by], out[i]];
  return out;
}
