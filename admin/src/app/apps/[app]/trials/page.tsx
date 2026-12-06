import { notFound } from 'next/navigation';

import { adminGate } from '@/app/components/admin-gate';
import { TrialsPanel } from '@/components/g-launcher/TrialsPanel';
import { StudioShell } from '@/components/studio/shell';
import { AppSlab, SlabCell, SoftPanel } from '@/components/studio/ui';
import { appMeta, appName, isAppId } from '@/lib/core/registry';
import { RecentTrials } from '@/components/g-launcher/RecentTrials';
import { readRecentTrials, readTrials, type TrialKind } from '@/lib/g-launcher/trials';

const KINDS: { kind: TrialKind; label: string }[] = [
  { kind: 'studio', label: 'Studio styles' },
  { kind: 'distro', label: 'Distros' },
];

export const dynamic = 'force-dynamic';

/**
 * G Launcher only: free trials. How many phones started one, how many are
 * running, and how many bought afterwards, per item. Conversion is reported
 * by the phone when a purchase lands after its trial.
 */
export default async function TrialsPage({ params }: { params: Promise<{ app: string }> }) {
  const gate = await adminGate();
  if (gate) return gate;
  const { app } = await params;
  if (!isAppId(app) || app !== 'g-launcher') notFound();

  const [{ summary, error }, recent] = await Promise.all([readTrials(), readRecentTrials(50)]);
  const meta = appMeta(app);
  const down = summary == null;
  const rate = summary && summary.total > 0 ? `${Math.round((summary.converted / summary.total) * 100)}%` : 'none yet';

  return (
    <StudioShell app={app}>
      <AppSlab
        tint={meta?.tint ?? '#E95420'}
        mark={meta?.mark ?? 'G'}
        crumb={appName(app)}
        title="Free trials"
        meta={down ? `Worker unreachable: ${error}` : undefined}
        figure={down ? 'unknown' : summary.total}
        figureLabel={
          down ? undefined : `trials · ${summary.active} running · ${summary.converted} bought after · ${rate}`
        }
        actions={
          summary ? (
            <span
              className={`rounded-full px-3 py-1.5 text-[12px] font-bold uppercase tracking-[0.06em] ${
                summary.settings.enabled ? 'bg-site-ok-soft text-site-ok' : 'bg-site-sunk text-site-ink-3'
              }`}
            >
              {summary.settings.enabled ? 'Live' : 'Off'}
            </span>
          ) : undefined
        }
        metrics={
          summary ? (
            <>
              {KINDS.map(({ kind, label }) => {
                const r = summary.byKind?.find((k) => k.kind === kind);
                const n = r?.trials ?? 0;
                return (
                  <SlabCell
                    key={kind}
                    label={summary.settings.kinds.includes(kind) ? label : `${label} · off`}
                    value={n}
                    note={`${r?.active ?? 0} running · ${r?.converted ?? 0} bought${
                      n > 0 ? ` · ${Math.round(((r?.converted ?? 0) / n) * 100)}%` : ''
                    }`}
                  />
                );
              })}
              <SlabCell label="This week" value={summary.week} />
            </>
          ) : undefined
        }
      />

      <TrialsPanel summary={summary} error={error} />


      {recent && <RecentTrials trials={recent.trials} now={recent.now} />}

      {summary && summary.byItem.length > 0 && (
        <SoftPanel title="By item" flush>
          <div className="overflow-x-auto">
            <table className="w-full min-w-[420px] text-left text-[12.5px]">
              <thead>
                <tr className="border-b border-site-line text-[10.5px] uppercase tracking-[0.08em] text-site-ink-3">
                  <th className="px-[18px] py-2">Item</th>
                  <th className="px-2 py-2 text-right">Trials</th>
                  <th className="px-[18px] py-2 text-right">Bought after</th>
                </tr>
              </thead>
              <tbody>
                {summary.byItem.map((r) => (
                  <tr key={r.item} className="border-b border-site-line last:border-b-0 text-site-ink">
                    <td className="px-[18px] py-2.5 font-mono">{r.item}</td>
                    <td className="px-2 py-2.5 text-right font-mono">{r.trials}</td>
                    <td className="px-[18px] py-2.5 text-right font-mono">{r.converted}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </SoftPanel>
      )}
    </StudioShell>
  );
}
