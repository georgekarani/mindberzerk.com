import { notFound } from 'next/navigation';

import { adminGate } from '@/app/components/admin-gate';
import { PhoneGuides } from '@/components/g-launcher/PhoneGuides';
import { StudioShell } from '@/components/studio/shell';
import { AppSlab, SlabCell } from '@/components/studio/ui';
import { appMeta, appName, isAppId } from '@/lib/core/registry';
import { readPhoneGuides } from '@/lib/g-launcher/phone-guides';

export const dynamic = 'force-dynamic';

/**
 * G Launcher only: the per-phone wording of the permission guides, signed into
 * `g-launcher/guides/guides.json`. A phone with no matching guide uses the
 * steps bundled in the app.
 */
export default async function PhoneGuidesPage({ params }: { params: Promise<{ app: string }> }) {
  const gate = await adminGate();
  if (gate) return gate;
  const { app } = await params;
  if (!isAppId(app) || app !== 'g-launcher') notFound();

  const state = await readPhoneGuides();
  const meta = appMeta(app);
  const families = new Set(state.guides.map((g) => g.family));

  return (
    <StudioShell app={app}>
      <AppSlab
        tint={meta?.tint ?? '#E95420'}
        mark={meta?.mark ?? 'G'}
        crumb={appName(app)}
        title="Phone guides"
        meta={state.error ? `Guide list unreadable: ${state.error}` : undefined}
        figure={state.guides.length}
        figureLabel="guides live"
        metrics={
          <>
            <SlabCell label="Gestures" value={state.guides.filter((g) => g.kind === 'accessibility').length} />
            <SlabCell label="Notifications" value={state.guides.filter((g) => g.kind === 'notifications').length} />
            <SlabCell label="Phone families" value={`${families.size} of 5`} />
            <SlabCell
              label="Published"
              value={state.generatedAt ? new Date(state.generatedAt * 1000).toISOString().slice(0, 10) : 'Never'}
            />
          </>
        }
      />
      <PhoneGuides initial={state.guides} blocked={state.error} />
    </StudioShell>
  );
}
