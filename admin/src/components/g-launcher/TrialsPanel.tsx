'use client';

import { useRouter } from 'next/navigation';
import { useState } from 'react';

import { SaveBar, SettingRow, Stepper, Switch } from '@/components/g-vpn/controls';
import { SoftPanel } from '@/components/studio/ui';
import type { TrialSettings, TrialSummary } from '@/lib/g-launcher/trials';

/**
 * The trial switches: on or off, how long a trial lasts, what can be tried,
 * and the per-network limit. Saved to the trials Worker; phones read it the
 * next time they open a style.
 */
export function TrialsPanel({ summary, error }: { summary: TrialSummary | null; error: string | null }) {
  const router = useRouter();
  const [saved, setSaved] = useState<TrialSettings | null>(summary?.settings ?? null);
  const [s, setS] = useState<TrialSettings | null>(summary?.settings ?? null);
  const [busy, setBusy] = useState(false);
  const [note, setNote] = useState<{ ok: boolean; message: string } | null>(null);

  if (!s || !saved) {
    return (
      <SoftPanel title="Trials" note="glauncher-trials Worker">
        <p className="text-[13px] leading-relaxed text-site-bad">{error ?? 'The trials Worker is not set up yet.'}</p>
        <p className="mt-2 font-mono text-[11.5px] text-site-ink-3">bash backend/glauncher-trials/setup.sh</p>
      </SoftPanel>
    );
  }

  const dirty = JSON.stringify(s) !== JSON.stringify(saved);
  const set = (patch: Partial<TrialSettings>) => {
    setNote(null);
    setS({ ...s, ...patch });
  };
  const toggleKind = (kind: 'studio' | 'distro', on: boolean) =>
    set({ kinds: on ? [...new Set([...s.kinds, kind])] : s.kinds.filter((k) => k !== kind) });

  const save = async () => {
    setBusy(true);
    setNote(null);
    try {
      const res = await fetch('/api/g-launcher/trials', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify(s),
      });
      const body = await res.json();
      if (res.ok) {
        setSaved(body.settings);
        setS(body.settings);
        setNote({ ok: true, message: 'Saved.' });
        router.refresh();
        setTimeout(() => setNote(null), 4000);
      } else {
        setNote({ ok: false, message: body.error ?? 'Could not save' });
      }
    } finally {
      setBusy(false);
    }
  };

  return (
    <>
      <SoftPanel
        title="Trials"
        note="one free trial per phone, ever"
        right={
          <span
            className={`rounded-full px-2.5 py-0.5 text-[11px] font-bold uppercase tracking-[0.06em] ${
              saved.enabled ? 'bg-site-ok-soft text-site-ok' : 'bg-site-sunk text-site-ink-3'
            }`}
          >
            {saved.enabled ? 'Live' : 'Off'}
          </span>
        }
      >
        <SettingRow title="Trials on" hint="Off hides Try for a day; trials already running finish as planned.">
          <Switch checked={s.enabled} onChange={(enabled) => set({ enabled })} label="Trials on" />
        </SettingRow>
        <SettingRow title="Trial length" hint="Applies to trials started after saving.">
          <Stepper value={s.hours} min={1} max={168} onChange={(hours) => set({ hours })} label="hours" suffix="hours" />
        </SettingRow>
        <SettingRow title="Studio styles can be tried">
          <Switch checked={s.kinds.includes('studio')} onChange={(on) => toggleKind('studio', on)} label="Studio styles" />
        </SettingRow>
        <SettingRow title="Distros can be tried" hint="Needs the distro trial in the app before it shows.">
          <Switch checked={s.kinds.includes('distro')} onChange={(on) => toggleKind('distro', on)} label="Distros" />
        </SettingRow>
        <SettingRow title="New trials per network, per day" hint="Carriers put many people behind one address, so keep it generous.">
          <Stepper value={s.perIpDay} min={1} max={1000} onChange={(perIpDay) => set({ perIpDay })} label="per day" />
        </SettingRow>
      </SoftPanel>
      <SaveBar dirty={dirty} busy={busy} note={note} onSave={save} onDiscard={() => setS(saved)} saveLabel="Save" />
    </>
  );
}
