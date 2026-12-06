import 'server-only';

/**
 * One free day of one paid item, once per phone, from the glauncher-trials
 * Worker. Same admin token as the other Workers (GVPN_ADMIN_TOKEN).
 */

export interface TrialSettings {
  enabled: boolean;
  /** How long a trial lasts, 1 to 168. */
  hours: number;
  /** What can be tried: 'studio' (Studio styles), later 'distro'. */
  kinds: ('studio' | 'distro')[];
  /** New trials per network address per day. */
  perIpDay: number;
}

export interface TrialSummary {
  settings: TrialSettings;
  total: number;
  week: number;
  active: number;
  converted: number;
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
