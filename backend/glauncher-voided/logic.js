/**
 * Pure helpers for the voided-purchases Worker, kept apart so `node --test`
 * covers them without a Worker runtime.
 */

/** Play's numeric voidedSource, as a word the panel can show. */
export const SOURCES = { 0: 'user', 1: 'developer', 2: 'google' };

/** Play's numeric voidedReason, as a word the panel can show. */
export const REASONS = {
  0: 'other',
  1: 'remorse',
  2: 'not_received',
  3: 'defective',
  4: 'accidental_purchase',
  5: 'fraud',
  6: 'friendly_fraud',
  7: 'chargeback',
  8: 'unacknowledged_purchase',
};

/** Play keeps voided purchases for 30 days; asking further back is an error. */
export const WINDOW_MS = 30 * 24 * 3600 * 1000;

/**
 * Where the next sync starts: one hour before the last voided time seen, so a
 * record Play publishes a little late is still caught, and never outside the
 * 30-day window.
 */
export function startTime(lastVoidedAt, now) {
  const floor = now - WINDOW_MS + 60 * 1000;
  if (!Number.isFinite(lastVoidedAt)) return floor;
  return Math.max(floor, lastVoidedAt - 3600 * 1000);
}

/** One API record as a row, or null when it lacks what a row needs. */
export function rowOf(record) {
  const orderId = String(record?.orderId ?? '');
  const token = String(record?.purchaseToken ?? '');
  const voidedAt = Number(record?.voidedTimeMillis);
  if (!orderId || !token || !Number.isFinite(voidedAt)) return null;
  return {
    orderId,
    token,
    purchasedAt: Number(record.purchaseTimeMillis) || 0,
    voidedAt,
    source: SOURCES[record.voidedSource] ?? 'unknown',
    reason: REASONS[record.voidedReason] ?? 'unknown',
  };
}

/** Purchase tokens from a request body: strings only, deduplicated, capped. */
export function tokensOf(body, max = 50) {
  const list = Array.isArray(body?.tokens) ? body.tokens : [];
  const out = new Set();
  for (const t of list) {
    if (typeof t === 'string' && t.length >= 10 && t.length <= 2048) out.add(t);
    if (out.size >= max) break;
  }
  return [...out];
}
