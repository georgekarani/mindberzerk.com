import { NextResponse } from 'next/server';

import { NotAuthorised, requireAdmin } from '@/lib/core/auth';
import { resetTrial, saveTrialSettings, type TrialKind, type TrialSettings } from '@/lib/g-launcher/trials';

/** Saves the trial switches. The Worker's admin token stays on the server. */
export const runtime = 'nodejs';

export async function POST(request: Request) {
  try {
    await requireAdmin();
  } catch (e) {
    if (e instanceof NotAuthorised) return NextResponse.json({ error: 'Not authorised' }, { status: 401 });
    throw e;
  }
  let body: TrialSettings;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: 'Expected JSON' }, { status: 400 });
  }
  const saved = await saveTrialSettings(body);
  if (!saved.ok) return NextResponse.json({ error: saved.error }, { status: 502 });
  return NextResponse.json({ ok: true, settings: saved.settings });
}

/** Gives one phone its trial of one kind back. */
export async function DELETE(request: Request) {
  try {
    await requireAdmin();
  } catch (e) {
    if (e instanceof NotAuthorised) return NextResponse.json({ error: 'Not authorised' }, { status: 401 });
    throw e;
  }
  let body: { device?: string; kind?: TrialKind };
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: 'Expected JSON' }, { status: 400 });
  }
  if (!body.device || (body.kind !== 'studio' && body.kind !== 'distro')) {
    return NextResponse.json({ error: 'device and kind are required' }, { status: 400 });
  }
  const done = await resetTrial(body.device, body.kind);
  if (!done.ok) return NextResponse.json({ error: done.error }, { status: 502 });
  return NextResponse.json({ ok: true });
}
