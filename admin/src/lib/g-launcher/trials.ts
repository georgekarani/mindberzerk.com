import 'server-only';

/**
 * Free trials from the glauncher-trials Worker: one per phone for each kind
 * (a Studio style, a distro), ever. Same admin token as the other Workers
 * (GVPN_ADMIN_TOKEN).
 */

export type TrialKind = 'studio' | 'distro';

export interface TrialSettings {
  enabled: boolean;
  /** How long a trial lasts, 1 to 168. */
  hours: number;
  /** What can be tried: 'studio' (Studio styles), later 'distro'. */
  kinds: TrialKind[];
  /** New trials per network address per day. */
  perIpDay: number;
}

export interface TrialSummary {
  settings: TrialSettings;
  total: number;
  week: number;
  active: number;
  converted: number;
  /** Per kind; absent from Workers deployed before distro trials. */
  byKind?: { kind: TrialKind; trials: number; active: number; converted: number }[];
  byItem: { item: string; trials: number; converted: number }[];
}

const BASE = process.env.GLAUNCHER_TRIALS_URL ?? 'https://glauncher-trials.mindberzerk.workers.dev';

function headers(): Record<string, string> {
  const t = process.env.GVPN_ADMIN_TOKEN;
  if (!t) throw new Error('GVPN_ADMIN_TOKEN is not set in the panel environment');
  return { authorization: `Bearer ${t}`, 'content-type': 'application/json' };
}

/** Never throws: an unreachable Worker is a named absence, not zeros. */
export async function readTrials(): Promise<{ summary: TrialSummary | null; error: string | null }> {
  try {
    const res = await fetch(`${BASE}/admin/summary`, { headers: headers(), cache: 'no-store', signal: AbortSignal.timeout(8000) });
    if (!res.ok) return { summary: null, error: `Trials Worker answered ${res.status}` };
    return { summary: (await res.json()) as TrialSummary, error: null };
  } catch (e) {
    return { summary: null, error: (e as Error).message || 'The trials Worker could not be reached.' };
  }
}

/** One trial with the phone it came from. `device` is the full hash; show a prefix. */
export interface RecentTrial {
  device: string;
  kind: TrialKind;
  item: string;
  startedAt: number;
  endsAt: number;
  converted: boolean;
  model: string | null;
  os: string | null;
  app: string | null;
}

/** The latest trials, newest first. Never throws. */
export async function readRecentTrials(limit = 50): Promise<{ now: number; trials: RecentTrial[] } | null> {
  try {
    const res = await fetch(`${BASE}/admin/recent?limit=${limit}`, {
      headers: headers(),
      cache: 'no-store',
      signal: AbortSignal.timeout(8000),
    });
    if (!res.ok) return null;
    return (await res.json()) as { now: number; trials: RecentTrial[] };
  } catch {
    return null;
  }
}

/** Give one phone its trial of [kind] back. For testing and support. */
export async function resetTrial(device: string, kind: TrialKind): Promise<{ ok: boolean; error?: string }> {
  const res = await fetch(`${BASE}/admin/trial`, {
    method: 'DELETE',
    headers: headers(),
    body: JSON.stringify({ device, kind }),
    cache: 'no-store',
  });
  return res.ok ? { ok: true } : { ok: false, error: `Trials Worker answered ${res.status}` };
}

export async function saveTrialSettings(next: TrialSettings): Promise<{ ok: boolean; error?: string; settings?: TrialSettings }> {
  const res = await fetch(`${BASE}/admin/settings`, {
    method: 'PUT',
    headers: headers(),
    body: JSON.stringify(next),
    cache: 'no-store',
  });
  if (!res.ok) return { ok: false, error: `Trials Worker answered ${res.status}` };
  return { ok: true, settings: (await res.json()) as TrialSettings };
}
