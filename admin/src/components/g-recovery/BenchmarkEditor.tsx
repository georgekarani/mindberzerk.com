'use client';

import { useMemo, useState } from 'react';

/**
 * The benchmark ranking editor.
 *
 * One table of phones with their public scores, the reference phone that
 * converts those scores to the app's scale, and the four tier cut-offs. The
 * score and tier columns are worked out here exactly as the app works them
 * out, so what this table shows is what a phone will show.
 *
 * ─── WHERE THE NUMBERS COME FROM ────────────────────────────────────────────
 *
 * Processor: the Geekbench 7 Android chart average, single and multi core.
 * Graphics: 3DMark Wild Life Extreme. Geekbench's own Vulkan score is not
 * used; it measures compute and ranks mid-range phones above flagships for
 * games.
 */

interface Phone {
  name: string;
  chip: string;
  lenses: number;
  gbSingle: number;
  gbMulti: number;
  wildLifeExtreme: number;
}

interface Tiers {
  s: number;
  a: number;
  b: number;
  c: number;
}

interface LadderDoc {
  id: 'bench-ladder';
  version: number;
  generatedAt?: string;
  reference: Phone;
  tiers: Tiers;
  phones: Phone[];
}

const TIER_KEYS = ['s', 'a', 'b', 'c'] as const;

const TIER_NAMES: Record<string, string> = {
  S: 'Flagship',
  A: 'Upper class',
  B: 'Mid range',
  C: 'Entry level',
  D: 'Basic',
};

const BLANK: Phone = {
  name: '',
  chip: '',
  lenses: 3,
  gbSingle: 0,
  gbMulti: 0,
  wildLifeExtreme: 0,
};

/** Same formula as `Ladder.indexOf` in the app: processor 0.6, graphics 0.4. */
function indexOf(p: Phone, ref: Phone): number {
  if (!p.gbSingle || !p.gbMulti || !p.wildLifeExtreme) return 0;
  const processor = Math.sqrt((p.gbSingle / ref.gbSingle) * (p.gbMulti / ref.gbMulti)) * 1000;
  const graphics = (p.wildLifeExtreme / ref.wildLifeExtreme) * 1000;
  return processor * 0.6 + graphics * 0.4;
}

function tierOf(index: number, t: Tiers): string {
  if (index >= t.s) return 'S';
  if (index >= t.a) return 'A';
  if (index >= t.b) return 'B';
  if (index >= t.c) return 'C';
  return 'D';
}

const TIER_TONE: Record<string, string> = {
  S: 'text-site-ok',
  A: 'text-site-ok',
  B: 'text-site-accent',
  C: 'text-site-plan',
  D: 'text-site-bad',
};

export function BenchmarkEditor({
  initial,
  liveVersion,
  unreachable,
}: {
  initial: unknown | null;
  liveVersion: number;
  unreachable: string | null;
}) {
  const [doc, setDoc] = useState<LadderDoc>(() => normalise(initial));
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<{ tone: 'ok' | 'bad'; text: string } | null>(null);

  // The reference sits in the list as a phone like any other, so it is shown
  // ranked among them; it always scores exactly 1000.
  const ranked = useMemo(() => {
    const rows = doc.phones.map((p, i) => ({ p, i, index: indexOf(p, doc.reference) }));
    rows.push({ p: doc.reference, i: -1, index: 1000 });
    return rows.sort((x, y) => y.index - x.index);
  }, [doc]);

  const counts = useMemo(() => {
    const byTier: Record<string, number> = { S: 0, A: 0, B: 0, C: 0, D: 0 };
    for (const r of ranked) byTier[tierOf(r.index, doc.tiers)] += 1;
    return byTier;
  }, [ranked, doc.tiers]);

  function patchPhone(i: number, patch: Partial<Phone>) {
    setDoc((d) => {
      if (i < 0) return { ...d, reference: { ...d.reference, ...patch } };
      const phones = [...d.phones];
      phones[i] = { ...phones[i], ...patch };
      return { ...d, phones };
    });
  }

  function addPhone() {
    setDoc((d) => ({ ...d, phones: [...d.phones, { ...BLANK }] }));
  }

  function removePhone(i: number) {
    setDoc((d) => ({ ...d, phones: d.phones.filter((_, j) => j !== i) }));
  }

  async function publish() {
    setBusy(true);
    setMessage(null);
    try {
      const document = { ...doc, version: doc.version + 1, generatedAt: new Date().toISOString() };
      const res = await fetch('/api/publish/content', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ packId: 'bench-ladder', document }),
      });
      const body = (await res.json()) as { error?: string; version?: number };
      if (!res.ok) {
        setMessage({ tone: 'bad', text: body.error ?? `HTTP ${res.status}` });
      } else {
        setDoc(document);
        setMessage({
          tone: 'ok',
          text: `Published pack v${body.version}. Phones pick it up on next launch.`,
        });
      }
    } catch (e) {
      setMessage({ tone: 'bad', text: e instanceof Error ? e.message : String(e) });
    } finally {
      setBusy(false);
    }
  }

  const blocked = unreachable !== null;

  return (
    <div className="space-y-4">
      {blocked && (
        <p className="rounded-[14px] border border-site-plan/40 bg-site-plan/10 px-4 py-3 text-[12.5px] text-site-ink">
          {unreachable}. Publishing is off: saving now would replace the live ranking with
          whatever is on this screen.
        </p>
      )}

      <div className="flex flex-wrap items-center gap-4 text-[12.5px] text-site-ink-3">
        <span>
          Live pack <strong className="text-site-ink">v{liveVersion || 0}</strong>
        </span>
        <span>
          Ranking <strong className="text-site-ink">v{doc.version}</strong>
        </span>
        <span>{doc.phones.length + 1} phones</span>
        {(['S', 'A', 'B', 'C', 'D'] as const).map((t) => (
          <span key={t}>
            <strong className={TIER_TONE[t]}>{t}</strong> {counts[t]}
          </span>
        ))}
      </div>

      {/* Tier cut-offs */}
      <section className="overflow-hidden rounded-[18px] border border-site-line bg-site-card shadow-site-soft">
        <header className="flex flex-wrap items-center gap-2.5 px-[18px] py-3.5">
          <h2 className="font-site-display text-[15px] font-bold tracking-[-0.015em] text-site-ink">
            Tiers
          </h2>
          <span className="text-[11.5px] text-site-ink-3">
            Lowest score in each tier. The reference phone scores 1000
          </span>
        </header>
        <div className="grid grid-cols-2 gap-3 border-t border-site-line p-4 sm:grid-cols-5">
          {TIER_KEYS.map((k) => (
            <label key={k} className="space-y-1">
              <span className="block text-[11px] font-semibold text-site-ink-3">
                <span className={TIER_TONE[k.toUpperCase()]}>{k.toUpperCase()}</span>{' '}
                {TIER_NAMES[k.toUpperCase()]}
              </span>
              <input
                type="number"
                value={doc.tiers[k]}
                onChange={(e) =>
                  setDoc((d) => ({ ...d, tiers: { ...d.tiers, [k]: Number(e.target.value) } }))
                }
                className={`${cell} border-site-line tabular-nums`}
              />
            </label>
          ))}
          <div className="space-y-1">
            <span className="block text-[11px] font-semibold text-site-ink-3">
              <span className={TIER_TONE.D}>D</span> Basic
            </span>
            <p className="px-2 py-1.5 text-[12.5px] text-site-ink-3">Below {doc.tiers.c}</p>
          </div>
        </div>
      </section>

      {/* Phones */}
      <section className="overflow-hidden rounded-[18px] border border-site-line bg-site-card shadow-site-soft">
        <header className="flex flex-wrap items-center gap-2.5 px-[18px] py-3.5">
          <h2 className="font-site-display text-[15px] font-bold tracking-[-0.015em] text-site-ink">
            Phones
          </h2>
          <span className="text-[11.5px] text-site-ink-3">
            Sorted by score. The highlighted row is the reference
          </span>
          <button type="button" onClick={addPhone} className={`${btn} ml-auto`}>
            Add phone
          </button>
        </header>

        <div className="overflow-x-auto border-t border-site-line">
          <table className="w-full min-w-[980px] border-collapse">
            <thead>
              <tr>
                <Th w="44px">Tier</Th>
                <Th>Phone</Th>
                <Th w="190px">Chip</Th>
                <Th w="70px">Lenses</Th>
                <Th w="96px">GB7 single</Th>
                <Th w="96px">GB7 multi</Th>
                <Th w="100px">3DMark WLE</Th>
                <Th w="72px">Score</Th>
                <Th w="34px"> </Th>
              </tr>
            </thead>
            <tbody>
              {ranked.map(({ p, i, index }) => {
                const tier = tierOf(index, doc.tiers);
                const isRef = i < 0;
                return (
                  <tr
                    key={isRef ? 'reference' : i}
                    className={`border-b border-site-line last:border-b-0 ${isRef ? 'bg-site-accent/[0.06]' : ''}`}
                  >
                    <td className={`px-3 py-1.5 text-[13px] font-bold ${TIER_TONE[tier]}`}>
                      {tier}
                    </td>
                    <td className="px-2 py-1.5">
                      <input
                        value={p.name}
                        onChange={(e) => patchPhone(i, { name: e.target.value })}
                        className={`${cell} font-semibold`}
                        placeholder="Galaxy S26"
                      />
                    </td>
                    <td className="px-2 py-1.5">
                      <input
                        value={p.chip}
                        onChange={(e) => patchPhone(i, { chip: e.target.value })}
                        className={cell}
                        placeholder="Snapdragon 8 Elite Gen 5"
                      />
                    </td>
                    <NumCell value={p.lenses} onChange={(v) => patchPhone(i, { lenses: v })} />
                    <NumCell value={p.gbSingle} onChange={(v) => patchPhone(i, { gbSingle: v })} />
                    <NumCell value={p.gbMulti} onChange={(v) => patchPhone(i, { gbMulti: v })} />
                    <NumCell
                      value={p.wildLifeExtreme}
                      onChange={(v) => patchPhone(i, { wildLifeExtreme: v })}
                    />
                    <td className="px-3 py-1.5 text-right text-[12.5px] font-semibold tabular-nums text-site-ink">
                      {index ? Math.round(index) : '-'}
                    </td>
                    <td className="px-1 py-1.5 text-center">
                      {isRef ? (
                        <span className="text-[10px] font-bold uppercase tracking-wide text-site-accent">
                          Ref
                        </span>
                      ) : (
                        <button
                          type="button"
                          onClick={() => removePhone(i)}
                          aria-label={`Remove ${p.name || 'phone'}`}
                          className="h-7 w-7 rounded-md text-site-ink-3 hover:bg-site-sunk hover:text-site-bad"
                        >
                          ×
                        </button>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </section>

      <div className="flex items-center gap-3">
        <button
          type="button"
          disabled={busy || blocked}
          onClick={publish}
          className="rounded-lg border border-site-accent bg-site-accent px-4 py-2 text-xs font-semibold text-white transition hover:bg-site-accent-deep disabled:opacity-45"
        >
          {busy ? 'Publishing' : 'Sign and publish'}
        </button>
        {message && (
          <span className={`text-[12.5px] ${message.tone === 'ok' ? 'text-site-ok' : 'text-site-plan'}`}>
            {message.text}
          </span>
        )}
      </div>
    </div>
  );
}

function NumCell({ value, onChange }: { value: number; onChange: (v: number) => void }) {
  return (
    <td className="px-2 py-1.5">
      <input
        type="number"
        inputMode="numeric"
        value={value || ''}
        onChange={(e) => onChange(Math.round(Number(e.target.value) || 0))}
        className={`${cell} text-right tabular-nums`}
      />
    </td>
  );
}

function Th({ children, w }: { children: React.ReactNode; w?: string }) {
  return (
    <th
      style={w ? { width: w } : undefined}
      className="border-b border-site-line px-2.5 py-2.5 text-left text-[9.5px] font-bold uppercase tracking-[0.11em] text-site-ink-3"
    >
      {children}
    </th>
  );
}

const cell =
  'w-full rounded-lg border border-transparent bg-transparent px-2 py-1.5 text-[12.5px] text-site-ink outline-none hover:border-site-line focus:border-site-accent focus:bg-site-page';

const btn =
  'rounded-lg border border-site-line bg-site-card px-3 py-1.5 text-xs font-semibold text-site-ink transition hover:border-site-ink-3/45';

/** Tolerant of anything, because the live document may predate a field. */
function normalise(raw: unknown): LadderDoc {
  const d = (typeof raw === 'object' && raw !== null ? raw : {}) as Partial<LadderDoc>;
  const phone = (p: unknown): Phone => {
    const o = (typeof p === 'object' && p !== null ? p : {}) as Partial<Phone>;
    return {
      name: String(o.name ?? ''),
      chip: String(o.chip ?? ''),
      lenses: Number(o.lenses ?? 3),
      gbSingle: Number(o.gbSingle ?? 0),
      gbMulti: Number(o.gbMulti ?? 0),
      wildLifeExtreme: Number(o.wildLifeExtreme ?? 0),
    };
  };
  return {
    id: 'bench-ladder',
    version: typeof d.version === 'number' ? d.version : 0,
    generatedAt: d.generatedAt,
    reference: phone(d.reference),
    tiers: {
      s: Number(d.tiers?.s ?? 2300),
      a: Number(d.tiers?.a ?? 1500),
      b: Number(d.tiers?.b ?? 950),
      c: Number(d.tiers?.c ?? 600),
    },
    phones: Array.isArray(d.phones) ? d.phones.map(phone) : [],
  };
}
