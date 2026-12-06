'use server';

import { revalidatePath } from 'next/cache';

import { NotAuthorised, requireAdmin } from '@/lib/core/auth';
import { deleteDraft, publishDrop, saveDraft, withdrawDrop } from '@/lib/g-launcher/style-drops';
import type { StyleDrop } from '@/lib/g-launcher/style-drop-types';

export type DropResult = { ok: true; message: string } | { ok: false; error: string };

const PATH = '/apps/g-launcher/styles';

/** Admin check, the action, a revalidate; any thrown message becomes the error. */
async function run(action: () => Promise<string>): Promise<DropResult> {
  try {
    await requireAdmin();
  } catch (e) {
    if (e instanceof NotAuthorised) return { ok: false, error: 'Not authorised' };
    throw e;
  }
  try {
    const message = await action();
    revalidatePath(PATH);
    return { ok: true, message };
  } catch (e) {
    return { ok: false, error: (e as Error).message || 'Something went wrong' };
  }
}

export async function saveDropDraftAction(drop: StyleDrop): Promise<DropResult> {
  return run(async () => {
    await saveDraft(drop);
    return 'Draft saved.';
  });
}

export async function publishDropAction(drop: StyleDrop): Promise<DropResult> {
  return run(async () => {
    await publishDrop(drop);
    return 'Published. Phones pick it up on their next sync.';
  });
}

export async function deleteDropDraftAction(id: string): Promise<DropResult> {
  return run(async () => {
    await deleteDraft(id);
    return 'Draft deleted.';
  });
}

export async function withdrawDropAction(id: string): Promise<DropResult> {
  return run(async () => {
    await withdrawDrop(id);
    return 'Withdrawn and kept as a draft.';
  });
}
