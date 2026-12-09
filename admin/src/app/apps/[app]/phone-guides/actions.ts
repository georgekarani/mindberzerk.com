'use server';

import { revalidatePath } from 'next/cache';

import { NotAuthorised, requireAdmin } from '@/lib/core/auth';
import type { PhoneGuide } from '@/lib/g-launcher/phone-guide-types';
import { publishPhoneGuides } from '@/lib/g-launcher/phone-guides';

export type GuidesResult = { ok: true; message: string } | { ok: false; error: string };

/** Sign and publish the whole guide list. */
export async function publishPhoneGuidesAction(guides: PhoneGuide[]): Promise<GuidesResult> {
  try {
    await requireAdmin();
  } catch (e) {
    if (e instanceof NotAuthorised) return { ok: false, error: 'Not authorised' };
    throw e;
  }
  try {
    await publishPhoneGuides(guides);
    revalidatePath('/apps/g-launcher/phone-guides');
    return { ok: true, message: 'Published. Phones read it the next time a guide opens.' };
  } catch (e) {
    return { ok: false, error: (e as Error).message || 'Something went wrong' };
  }
}
