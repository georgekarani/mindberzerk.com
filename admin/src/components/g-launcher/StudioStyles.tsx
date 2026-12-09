'use client';

import { useRouter } from 'next/navigation';
import { useState, useTransition } from 'react';

import { setStudioStylesAction } from '@/app/apps/[app]/status/actions';
import { Switch } from '@/components/g-vpn/controls';
import {
  STATUS_BATTERY_SHAPES,
  STATUS_ICON_SETS,
  type StudioStyles as Styles,
} from '@/lib/g-launcher/status-pack-types';

/**
 * Which bar styles need Studio. A switch on means Studio: picking that style
 * on the phone opens Google Play Billing. Saved into the signed pack list.
 */
export function StudioStyles({ studio, blocked }: { studio: Styles; blocked: string | null }) {
  const router = useRouter();
  const [value, setValue] = useState<Styles>(studio);
  const [note, setNote] = useState<{ ok: boolean; message: string } | null>(null);
  const [pending, start] = useTransition();
  const changed =
    value.iconSets.join() !== studio.iconSets.join() || value.batteryShapes.join() !== studio.batteryShapes.join();

  const flip = (key: keyof Styles, id: string, on: boolean) =>
    setValue((v) => ({ ...v, [key]: on ? [...v[key], id] : v[key].filter((x) => x !== id) }));

  const save = () =>
    start(async () => {
      const r = await setStudioStylesAction(value);
      setNote(r.ok ? { ok: true, message: r.message } : { ok: false, message: r.error });
      if (r.ok) router.refresh();
    });

  const group = (title: string, key: keyof Styles, items: readonly { id: string; label: string }[]) => (
    <div className="flex flex-col gap-3">
      <h3 className="text-[12px] font-semibold uppercase tracking-[0.08em] text-site-ink-3">{title}</h3>
      {items.map((item) => (
        <div key={item.id} className="flex items-center justify-between gap-4">
          <span className="text-[15px] text-site-ink">{item.label}</span>
          <span className="flex items-center gap-3">
            <span className="text-[12px] text-site-ink-3">{value[key].includes(item.id) ? 'Studio' : 'Free'}</span>
            <Switch
              checked={value[key].includes(item.id)}
              onChange={(on) => flip(key, item.id, on)}
              label={`${item.label} needs Studio`}
              disabled={pending || blocked != null}
            />
          </span>
        </div>
      ))}
    </div>
  );

  return (
    <section aria-label="Studio styles" className="mt-10 rounded-[28px] bg-site-card p-7">
      <h2 className="font-site-display text-[24px] font-bold text-site-ink">Studio styles</h2>
      <div className="mt-6 grid gap-8 sm:grid-cols-2">
        {group('Icon sets', 'iconSets', STATUS_ICON_SETS)}
        {group('Battery', 'batteryShapes', STATUS_BATTERY_SHAPES)}
      </div>
      <div className="mt-7 flex items-center gap-4">
        <button
          type="button"
          disabled={!changed || pending || blocked != null}
          onClick={save}
          className="h-12 rounded-full bg-site-solid px-6 text-[14px] font-semibold text-site-solid-ink disabled:opacity-50"
        >
          Save and publish
        </button>
        {note && <p className={`text-[13px] ${note.ok ? 'text-site-ink-3' : 'text-site-bad'}`}>{note.message}</p>}
      </div>
    </section>
  );
}
