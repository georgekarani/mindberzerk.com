import { notFound } from 'next/navigation';

import { adminGate } from '@/app/components/admin-gate';
import { BenchmarkEditor } from '@/components/g-recovery/BenchmarkEditor';
import { StudioShell } from '@/components/studio/shell';
import { AppSlab, SlabButton } from '@/components/studio/ui';
import { appMeta, appName, isAppId } from '@/lib/core/registry';
import { readPublishedContent } from '@/lib/g-recovery/content-read';
// The ranking compiled into the APK, so a first publish starts from what
// phones already show instead of an empty table.
import bundledLadder from '@/lib/g-recovery/seeds/bench-ladder.json';

export const dynamic = 'force-dynamic';

/**
 * Benchmarks: the phones a run is ranked among, the reference phone and the
 * tier cut-offs, published as the `bench-ladder` registry pack.
 *
 * G RECOVERY ONLY, like every other content editor: the launcher has no
 * benchmark, and an editor that publishes into a prefix nothing reads is
 * worse than no screen.
 */
export default async function BenchmarksPage({
  params,
}: {
  params: Promise<{ app: string }>;
}) {
  const gate = await adminGate();
  if (gate) return gate;

  const { app } = await params;
  if (!isAppId(app)) notFound();
  if (app !== 'g-recovery') notFound();

  const published = await readPublishedContent('bench-ladder');
  const meta = appMeta(app);

  return (
    <StudioShell app={app}>
      <AppSlab
        tint={meta?.tint ?? '#4c8dff'}
        mark={meta?.mark ?? 'R'}
        crumb={appName(app)}
        title="Benchmarks"
        meta={
          published.version > 0
            ? `registries/bench-ladder, live at v${published.version}`
            : 'not published, starting from the copy in the app'
        }
        actions={<SlabButton href={`/apps/${app}/packs`}>CDN objects</SlabButton>}
      />

      <BenchmarkEditor
        // Never seed over an unreadable bucket: publishing then would
        // overwrite a live ranking with the APK copy.
        initial={published.document ?? (published.unreachable ? null : bundledLadder)}
        liveVersion={published.version}
        unreachable={published.unreachable}
      />
    </StudioShell>
  );
}
