import { notFound } from 'next/navigation';

import { adminGate } from '@/app/components/admin-gate';
import { StyleDrops } from '@/components/g-launcher/StyleDrops';
import { StudioShell } from '@/components/studio/shell';
import { AppSlab, SlabCell } from '@/components/studio/ui';
import { appMeta, appName, isAppId } from '@/lib/core/registry';
import { BUILT_IN_STYLE_IDS } from '@/lib/g-launcher/style-drop-types';
import { readDrops } from '@/lib/g-launcher/style-drops';

export const dynamic = 'force-dynamic';

const MONTH = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'long', timeZone: 'UTC' });

/**
 * G Launcher only: Studio styles and the monthly drops. A drop is a recipe,
 * signed into `g-launcher/studio/styles.json`, that phones on 6.3.0 or later
 * show from its day. Studio owners get every drop; others can try one.
 */
export default async function StylesPage({ params }: { params: Promise<{ app: string }> }) {
  const gate = await adminGate();
  if (gate) return gate;
  const { app } = await params;
  if (!isAppId(app) || app !== 'g-launcher') notFound();

  const state = await readDrops();
  const meta = appMeta(app);
  const today = new Date().toISOString().slice(0, 10);
  const live = state.published.filter((d) => d.from <= today);
  const next = state.published.filter((d) => d.from > today).sort((a, b) => a.from.localeCompare(b.from))[0];

  return (
    <StudioShell app={app}>
      <AppSlab
        tint={meta?.tint ?? '#E95420'}
        mark={meta?.mark ?? 'G'}
        crumb={appName(app)}
        title="Styles"
        meta={state.error ? `Drop file unreadable: ${state.error}` : undefined}
        figure={BUILT_IN_STYLE_IDS.length + live.length}
        figureLabel={`styles live, ${live.length} of them dropped`}
        metrics={
          <>
            <SlabCell label="Next drop" value={next ? MONTH.format(new Date(next.from)) : 'none scheduled'} />
            <SlabCell label="Drafts" value={state.drafts.length} />
            <SlabCell label="Oldest app that draws drops" value="6.3.0" />
          </>
        }
      />
      <StyleDrops published={state.published} drafts={state.drafts} today={today} blocked={state.error} />
    </StudioShell>
  );
}
