'use server';

import { revalidatePath } from 'next/cache';

import { NotAuthorised, requireAdmin } from '@/lib/core/auth';
import type { StatusFileRef, StatusPackDraft, StatusRole, StudioStyles } from '@/lib/g-launcher/status-pack-types';
import {
  deleteStatusDraft,
  publishStatusPack,
  saveStatusDraft,
  setStudioStyles,
  uploadStatusFile,
  withdrawStatusPack,
} from '@/lib/g-launcher/status-packs';

export type StatusResult = { ok: true; message: string } | { ok: false; error: string };
export type UploadResult = { ok: true; file: StatusFileRef } | { ok: false; error: string };

const PATH = '/apps/g-launcher/status';

/** Admin check, the action, a revalidate; any thrown message becomes the error. */
async function run(action: () => Promise<string>): Promise<StatusResult> {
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

export async function saveStatusDraftAction(pack: StatusPackDraft): Promise<StatusResult> {
  return run(async () => {
    await saveStatusDraft(pack);
    return 'Draft saved.';
  });
}

export async function publishStatusPackAction(pack: StatusPackDraft): Promise<StatusResult> {
  return run(async () => {
    await publishStatusPack(pack);
    return 'Published. Phones pick it up the next time the Status bar page opens.';
  });
}

export async function setStudioStylesAction(next: StudioStyles): Promise<StatusResult> {
  return run(async () => {
    await setStudioStyles(next);
    return 'Saved. Phones pick it up the next time the Status bar page opens.';
  });
}

export async function deleteStatusDraftAction(id: string): Promise<StatusResult> {
  return run(async () => {
    await deleteStatusDraft(id);
    return 'Draft deleted.';
  });
}

export async function withdrawStatusPackAction(id: string): Promise<StatusResult> {
  return run(async () => {
    await withdrawStatusPack(id);
    return 'Withdrawn and kept as a draft.';
  });
}

/** One file from the editor. The draft itself is saved separately. */
export async function uploadStatusFileAction(form: FormData): Promise<UploadResult> {
  try {
    await requireAdmin();
  } catch (e) {
    if (e instanceof NotAuthorised) return { ok: false, error: 'Not authorised' };
    throw e;
  }
  try {
    const id = String(form.get('id') ?? '');
    const role = String(form.get('role') ?? '') as StatusRole;
    const file = form.get('file');
    if (!(file instanceof File)) return { ok: false, error: 'No file.' };
    const ref = await uploadStatusFile(id, role, Buffer.from(await file.arrayBuffer()));
    return { ok: true, file: ref };
  } catch (e) {
    return { ok: false, error: (e as Error).message || 'Upload failed' };
  }
}
