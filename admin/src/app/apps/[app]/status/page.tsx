import { notFound } from 'next/navigation';

import { adminGate } from '@/app/components/admin-gate';
import { StatusPacks } from '@/components/g-launcher/StatusPacks';
import { StudioStyles } from '@/components/g-launcher/StudioStyles';
import { StudioShell } from '@/components/studio/shell';
import { AppSlab, SlabCell } from '@/components/studio/ui';
import { appMeta, appName, isAppId } from '@/lib/core/registry';
import { STATUS_MAX_PACK_BYTES } from '@/lib/g-launcher/status-pack-types';
import { readStatusPacks } from '@/lib/g-launcher/status-packs';

export const dynamic = 'force-dynamic';

/**
 * G Launcher only: status bar packs. Each pack dresses the custom status bar
 * (stickers, battery, background, icons, clock) and is signed into
 * `g-launcher/status/stickers.json`; phones on 6.3.0+63 download a pack's files
 * only when it is worn.
 */
export default async function StatusPage({ params }: { params: Promise<{ app: string }> }) {
  const gate = await adminGate();
  if (gate) return gate;
  const { app } = await params;
  if (!isAppId(app) || app !== 'g-launcher') notFound();

  const state = await readStatusPacks();
  const meta = appMeta(app);
  const today = new Date().toISOString().slice(0, 10);
  const live = state.published.filter((p) => p.from <= today);
  const largest = Math.max(0, ...state.published.map((p) => p.files.reduce((n, f) => n + f.bytes, 0)));
  const cdnBase = (process.env.CDN_BASE_URL ?? 'https://cdn.mindberzerk.com').replace(/\/+$/, '');

  return (
    <StudioShell app={app}>
      <AppSlab
        tint={meta?.tint ?? '#E95420'}
        mark={meta?.mark ?? 'G'}
        crumb={appName(app)}
        title="Status bar"
        meta={state.error ? `Pack list unreadable: ${state.error}` : undefined}
        figure={live.length}
        figureLabel="packs live"
        metrics={
          <>
            <SlabCell label="Free" value={state.published.filter((p) => p.tier === 'free').length} />
            <SlabCell label="Studio" value={state.published.filter((p) => p.tier === 'studio').length} />
            <SlabCell label="Drafts" value={state.drafts.length} />
            <SlabCell label="Largest pack" value={`${Math.ceil(largest / 1024)} of ${STATUS_MAX_PACK_BYTES / 1024} KB`} />
          </>
        }
      />
      <StudioStyles studio={state.studio} blocked={state.error} />
      <StatusPacks
        published={state.published}
        drafts={state.drafts}
        today={today}
        blocked={state.error}
        cdnBase={cdnBase}
      />
    </StudioShell>
  );
}
