/**
 * G Launcher voided purchases: refunds, chargebacks and revocations, read
 * daily from Play's Voided Purchases API.
 *
 * The phone already drops a refunded product on its own (it re-reads Play's
 * purchase list). This is the record on the server side: what was taken back,
 * when and why, for the panel, and a lookup a client can use to confirm a
 * purchase token has not been voided.
 *
 * Free tier only: one Worker, one D1 database, one daily cron. Purchase tokens
 * are kept as SHA-256 hashes, never raw.
 *
 *   POST /check            which of these tokens were voided    {tokens: []}
 *   GET  /admin/voided     latest voided orders and counts      (admin token)
 *   POST /admin/sync       run the daily sync now               (admin token)
 */

import { rowOf, startTime, tokensOf } from './logic.js';

const PACKAGE = 'com.mindhunter.g_launcher';
const API = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE}/purchases/voidedpurchases`;
// Play's own page cap for this endpoint.
const PAGE = 1000;

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;
    const method = request.method;
    try {
      if (method === 'POST' && path === '/check') return await check(request, env);
      if (path.startsWith('/admin/')) {
        if (!isAdmin(request, env)) return json({ error: 'unauthorised' }, 401);
        if (path === '/admin/voided' && method === 'GET') return await list(url, env);
        if (path === '/admin/sync' && method === 'POST') return json(await sync(env));
      }
      return json({ error: 'not found' }, 404);
    } catch (e) {
      return json({ error: 'failed', message: String(e?.message ?? e) }, 500);
    }
  },

  async scheduled(_event, env, ctx) {
    ctx.waitUntil(sync(env));
  },
};

/** Fetch everything voided since the last sync and store it. */
async function sync(env) {
  if (!env.PLAY_SERVICE_ACCOUNT) return { ok: false, error: 'PLAY_SERVICE_ACCOUNT not set' };
  const now = Date.now();
  const last = await env.DB.prepare("SELECT value FROM sync WHERE key = 'lastVoidedAt'").first();
  const from = startTime(last ? Number(last.value) : NaN, now);

  const access = await googleToken(env);
  let pageToken = '';
  let stored = 0;
  let newest = last ? Number(last.value) : 0;

  do {
    const q = new URLSearchParams({ startTime: String(from), endTime: String(now), maxResults: String(PAGE), type: '0' });
    if (pageToken) q.set('token', pageToken);
    const res = await fetch(`${API}?${q}`, { headers: { authorization: `Bearer ${access}` } });
    if (!res.ok) throw new Error(`Play voided purchases: ${res.status} ${await res.text()}`);
    const body = await res.json();

    const rows = (body.voidedPurchases ?? []).map(rowOf).filter(Boolean);
    const statements = [];
    for (const r of rows) {
      statements.push(
        env.DB.prepare(
          `INSERT OR IGNORE INTO voided (order_id, token_hash, purchased_at, voided_at, source, reason, seen_at)
           VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)`,
        ).bind(r.orderId, await sha256(r.token), r.purchasedAt, r.voidedAt, r.source, r.reason, now),
      );
      if (r.voidedAt > newest) newest = r.voidedAt;
    }
    if (statements.length) {
      const results = await env.DB.batch(statements);
      stored += results.reduce((n, x) => n + (x.meta?.changes ?? 0), 0);
    }
    pageToken = body.tokenPagination?.nextPageToken ?? '';
  } while (pageToken);

  if (newest) {
    await env.DB.prepare(
      "INSERT INTO sync (key, value) VALUES ('lastVoidedAt', ?1) ON CONFLICT(key) DO UPDATE SET value = ?1",
    ).bind(String(newest)).run();
  }
  await env.DB.prepare(
    "INSERT INTO sync (key, value) VALUES ('lastRunAt', ?1) ON CONFLICT(key) DO UPDATE SET value = ?1",
  ).bind(String(now)).run();
  return { ok: true, from, stored };
}

/** Which of the posted purchase tokens Play has voided. */
async function check(request, env) {
  const tokens = tokensOf(await request.json().catch(() => ({})));
  if (!tokens.length) return json({ voided: [] });
  const hashes = await Promise.all(tokens.map(sha256));
  const marks = hashes.map((_, i) => `?${i + 1}`).join(',');
  const rows = await env.DB.prepare(`SELECT token_hash FROM voided WHERE token_hash IN (${marks})`)
    .bind(...hashes)
    .all();
  const hit = new Set((rows.results ?? []).map((r) => r.token_hash));
  return json({ voided: tokens.filter((_, i) => hit.has(hashes[i])) });
}

/** Latest voided orders, with totals by reason, for the panel. */
async function list(url, env) {
  const limit = Math.min(Math.max(Number(url.searchParams.get('limit')) || 50, 1), 500);
  const recent = await env.DB.prepare(
    'SELECT order_id, purchased_at, voided_at, source, reason FROM voided ORDER BY voided_at DESC LIMIT ?1',
  ).bind(limit).all();
  const byReason = await env.DB.prepare('SELECT reason, COUNT(*) AS n FROM voided GROUP BY reason ORDER BY n DESC').all();
  const lastRun = await env.DB.prepare("SELECT value FROM sync WHERE key = 'lastRunAt'").first();
  return json({
    lastRunAt: lastRun ? Number(lastRun.value) : null,
    byReason: byReason.results ?? [],
    recent: recent.results ?? [],
  });
}

// ── Google ──────────────────────────────────────────────────────────────────

/** OAuth token for the Play Developer API from the service account (RS256 JWT). */
async function googleToken(env) {
  const sa = JSON.parse(env.PLAY_SERVICE_ACCOUNT);
  const now = Math.floor(Date.now() / 1000);
  const b64 = (o) => base64url(new TextEncoder().encode(JSON.stringify(o)));
  const unsigned = `${b64({ alg: 'RS256', typ: 'JWT' })}.${b64({
    iss: sa.client_email,
    scope: 'https://www.googleapis.com/auth/androidpublisher',
    aud: 'https://oauth2.googleapis.com/token',
    iat: now,
    exp: now + 3600,
  })}`;
  const pem = sa.private_key.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '');
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey('pkcs8', der, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign']);
  const sig = new Uint8Array(await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(unsigned)));
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${unsigned}.${base64url(sig)}`,
  });
  if (!res.ok) throw new Error(`Google token: ${res.status}`);
  return (await res.json()).access_token;
}

// ── Helpers ─────────────────────────────────────────────────────────────────

function isAdmin(request, env) {
  const got = request.headers.get('authorization') ?? '';
  return Boolean(env.ADMIN_TOKEN) && got === `Bearer ${env.ADMIN_TOKEN}`;
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  });
}

function base64url(bytes) {
  return btoa(String.fromCharCode(...bytes)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function sha256(text) {
  const d = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text));
  return [...new Uint8Array(d)].map((b) => b.toString(16).padStart(2, '0')).join('');
}
