'use client';

import { useRouter } from 'next/navigation';
import { useState } from 'react';

import { SoftPanel } from '@/components/studio/ui';
import type { RecentTrial } from '@/lib/g-launcher/trials';

/**
 * The latest trials with the phone each came from. The device is a hash of
 * the phone's Android ID, shown as its first eight characters: enough to tell
 * phones apart, nothing that identifies a person. Reset gives that phone its
 * trial of that kind back, for testing and support.
 */
export function RecentTrials({ trials, now }: { trials: RecentTrial[]; now: number }) {
  const router = useRouter();
  const [busy, setBusy] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const reset = async (t: RecentTrial) => {
    const key = `${t.device}:${t.kind}`;
    if (!window.confirm(`Give phone ${t.device.slice(0, 8)} its ${t.kind === 'studio' ? 'style' : 'distro'} trial back?`)) return;
    setBusy(key);
    setError(null);
    try {
      const res = await fetch('/api/g-launcher/trials', {
        method: 'DELETE',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ device: t.device, kind: t.kind }),
      });
      if (!res.ok) setError((await res.json()).error ?? 'Could not reset');
      else router.refresh();
    } finally {
      setBusy(null);
    }
  };

  return (
    <SoftPanel title="Recent trials" note="newest first" flush>
      {error && <p className="px-[18px] pb-2 text-[12.5px] text-site-bad">{error}</p>}
      {trials.length === 0 ? (
        <p className="px-[18px] pb-5 text-[13px] text-site-ink-3">No trials yet.</p>
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full min-w-[760px] text-left text-[12.5px]">
            <thead>
              <tr className="border-b border-site-line text-[10.5px] uppercase tracking-[0.08em] text-site-ink-3">
                <th className="px-[18px] py-2">Phone</th>
                <th className="px-2 py-2">Device</th>
                <th className="px-2 py-2">Item</th>
                <th className="px-2 py-2">Started</th>
                <th className="px-2 py-2">Status</th>
                <th className="px-[18px] py-2 text-right" aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {trials.map((t) => {
                const running = t.endsAt > now;
                const status = t.converted ? 'Bought' : running ? `${Math.max(1, Math.round((t.endsAt - now) / 3_600_000))} h left` : 'Ended';
                const tone = t.converted ? 'text-site-ok' : running ? 'text-site-ink' : 'text-site-ink-3';
                const key = `${t.device}:${t.kind}`;
                return (
                  <tr key={key} className="border-b border-site-line last:border-b-0 text-site-ink">
                    <td className="px-[18px] py-2.5">
                      <div className="font-medium">{t.model ?? 'Unknown phone'}</div>
                      <div className="text-[11.5px] text-site-ink-3">
                        {[t.os, t.app && `app ${t.app}`].filter(Boolean).join(' · ') || 'no details sent'}
                      </div>
                    </td>
                    <td className="px-2 py-2.5 font-mono text-site-ink-3" title={t.device}>
                      {t.device.slice(0, 8)}
                    </td>
                    <td className="px-2 py-2.5 font-mono">{t.item}</td>
                    <td className="px-2 py-2.5 whitespace-nowrap text-site-ink-3">
                      {new Date(t.startedAt).toISOString().slice(0, 16).replace('T', ' ')}
                    </td>
                    <td className={`px-2 py-2.5 whitespace-nowrap ${tone}`}>{status}</td>
                    <td className="px-[18px] py-2.5 text-right">
                      <button
                        type="button"
                        onClick={() => reset(t)}
                        disabled={busy === key}
                        className="rounded-[10px] border border-site-line px-3 py-1.5 text-[12px] font-semibold text-site-ink hover:bg-site-sunk disabled:opacity-50"
                      >
                        {busy === key ? 'Resetting' : 'Reset'}
                      </button>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}
    </SoftPanel>
  );
}
