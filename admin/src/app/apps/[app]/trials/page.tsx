import { notFound } from 'next/navigation';

import { adminGate } from '@/app/components/admin-gate';
import { TrialsPanel } from '@/components/g-launcher/TrialsPanel';
import { StudioShell } from '@/components/studio/shell';
import { AppSlab, SlabCell, SoftPanel } from '@/components/studio/ui';
import { appMeta, appName, isAppId } from '@/lib/core/registry';
import { readTrials } from '@/lib/g-launcher/trials';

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

  const { summary, error } = await readTrials();
  const meta = appMeta(app);
  const down = summary == null;
  const rate = summary && summary.total > 0 ? `${Math.round((summary.converted / summary.total) * 100)}%` : 'none yet';

  return (
    <StudioShell app={app}>
      <AppSlab
        tint={meta?.tint ?? '#E95420'}
        mark={meta?.mark ?? 'G'}
        crumb={appName(app)}
        title="Trials"
        meta={down ? `Worker unreachable: ${error}` : 'one free day per phone, ever'}
        metrics={
          <>
            <SlabCell label="Trials" value={down ? 'unknown' : summary.total} measured={!down} note={down ? undefined : `${summary.week} this week`} />
            <SlabCell label="Running now" value={down ? 'unknown' : summary.active} measured={!down} />
            <SlabCell label="Bought after" value={down ? 'unknown' : summary.converted} measured={!down} note={down ? undefined : rate} />
          </>
        }
      />

      <TrialsPanel summary={summary} error={error} />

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
