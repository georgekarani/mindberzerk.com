/**
 * G Launcher trials: one free day of one paid item, once per phone, ever.
 *
 * The phone sends a SHA-256 of its Android ID (salted in the app), which
 * survives reinstalls and clearing data, so a trial cannot be restarted by
 * starting over. The raw ID never arrives here, and no IP is stored: the
 * abuse limit keys on a scrambled, daily-rotating code instead.
 *
 * Free tier only: one Worker, one D1 database, one daily cron.
 *
 *   GET  /trial?device=<hash>   settings and this phone's trial, if any
 *   POST /trial                 start this phone's one trial   {device, item}
 *   POST /converted             the phone bought after its trial {device}
 *   GET  /admin/settings        PUT /admin/settings              (admin token)
 *   GET  /admin/summary         counts, conversions, by item     (admin token)
 */

const DEVICE_RE = /^[0-9a-f]{64}$/;
// `studio:<styleId>` today; `distro:<packId>` when distros get trials.
const ITEM_RE = /^(studio|distro):[a-z0-9_-]{1,40}$/;
const HOUR = 3600 * 1000;

const DEFAULTS = { enabled: true, hours: 24, kinds: ['studio'], perIpDay: 30 };

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;
    const method = request.method;
    try {
      if (method === 'GET' && path === '/trial') return await getTrial(url, env);
      if (method === 'POST' && path === '/trial') return await startTrial(request, env);
      if (method === 'POST' && path === '/converted') return await converted(request, env);
      if (path.startsWith('/admin/')) {
        if (!isAdmin(request, env)) return json({ error: 'unauthorised' }, 401);
        if (path === '/admin/settings' && method === 'GET') return json(await settings(env));
        if (path === '/admin/settings' && method === 'PUT') return await saveSettings(request, env);
        if (path === '/admin/summary' && method === 'GET') return await summary(env);
      }
      return json({ error: 'not found' }, 404);
    } catch (e) {
      return json({ error: 'failed', message: String(e?.message ?? e) }, 500);
    }
  },

  /** Daily: drop yesterday's abuse counters. Trials are kept for good. */
  async scheduled(_event, env, ctx) {
    ctx.waitUntil(env.DB.prepare('DELETE FROM throttle WHERE day <> ?').bind(today()).run());
  },
};

async function getTrial(url, env) {
  const device = url.searchParams.get('device') ?? '';
  if (!DEVICE_RE.test(device)) return json({ error: 'bad device' }, 400);
  const s = await settings(env);
  const row = await env.DB.prepare('SELECT * FROM trials WHERE device = ?').bind(device).first();
  return json({ ...publicSettings(s), now: Date.now(), trial: row ? trialOf(row) : null });
}

async function startTrial(request, env) {
  const body = await request.json().catch(() => ({}));
  const device = String(body.device ?? '');
  const item = String(body.item ?? '');
  if (!DEVICE_RE.test(device)) return json({ error: 'bad device' }, 400);
  if (!ITEM_RE.test(item)) return json({ error: 'bad item' }, 400);

  const s = await settings(env);
  if (!s.enabled) return json({ error: 'trials are off', ...publicSettings(s) }, 403);
  if (!s.kinds.includes(item.split(':')[0])) return json({ error: 'no trial for this kind', ...publicSettings(s) }, 403);

  // ONCE PER PHONE: an existing row is the answer, never replaced.
  const existing = await env.DB.prepare('SELECT * FROM trials WHERE device = ?').bind(device).first();
  if (existing) return json({ error: 'already used', now: Date.now(), trial: trialOf(existing) }, 409);

  if (!(await allowed(request, env, s.perIpDay))) return json({ error: 'too many trials from this network today' }, 429);

  const now = Date.now();
  const endsAt = now + s.hours * HOUR;
  // INSERT OR IGNORE closes the race of two taps: the loser reads the winner.
  await env.DB.prepare('INSERT OR IGNORE INTO trials (device, item, started_at, ends_at) VALUES (?, ?, ?, ?)')
    .bind(device, item, now, endsAt)
    .run();
  const row = await env.DB.prepare('SELECT * FROM trials WHERE device = ?').bind(device).first();
  return json({ now, trial: trialOf(row) }, 201);
}

async function converted(request, env) {
  const body = await request.json().catch(() => ({}));
  const device = String(body.device ?? '');
  if (!DEVICE_RE.test(device)) return json({ error: 'bad device' }, 400);
  await env.DB.prepare('UPDATE trials SET converted_at = ? WHERE device = ? AND converted_at IS NULL')
    .bind(Date.now(), device)
    .run();
  return json({ ok: true });
}

async function summary(env) {
  const now = Date.now();
  const week = now - 7 * 24 * HOUR;
  const totals = await env.DB.prepare(
    `SELECT COUNT(*) AS total,
            SUM(CASE WHEN started_at >= ? THEN 1 ELSE 0 END) AS week,
            SUM(CASE WHEN ends_at > ? THEN 1 ELSE 0 END) AS active,
            SUM(CASE WHEN converted_at IS NOT NULL THEN 1 ELSE 0 END) AS converted
       FROM trials`,
  ).bind(week, now).first();
  const byItem = await env.DB.prepare(
    `SELECT item, COUNT(*) AS trials, SUM(CASE WHEN converted_at IS NOT NULL THEN 1 ELSE 0 END) AS converted
       FROM trials GROUP BY item ORDER BY trials DESC LIMIT 50`,
  ).all();
  return json({
    settings: await settings(env),
    total: totals?.total ?? 0,
    week: totals?.week ?? 0,
    active: totals?.active ?? 0,
    converted: totals?.converted ?? 0,
    byItem: byItem.results ?? [],
  });
}

async function settings(env) {
  const row = await env.DB.prepare("SELECT value FROM settings WHERE key = 'trials'").first();
  return clean(row ? JSON.parse(row.value) : {});
}

async function saveSettings(request, env) {
  const next = clean(await request.json().catch(() => ({})));
  await env.DB.prepare("INSERT INTO settings (key, value) VALUES ('trials', ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value")
    .bind(JSON.stringify(next))
    .run();
  return json(next);
}

/** Every setting bounded, so a bad save cannot hand out week-long trials. */
function clean(raw) {
  const hours = Number.isFinite(raw?.hours) ? Math.round(raw.hours) : DEFAULTS.hours;
  const perIpDay = Number.isFinite(raw?.perIpDay) ? Math.round(raw.perIpDay) : DEFAULTS.perIpDay;
  const kinds = Array.isArray(raw?.kinds) ? raw.kinds.filter((k) => k === 'studio' || k === 'distro') : DEFAULTS.kinds;
  return {
    enabled: typeof raw?.enabled === 'boolean' ? raw.enabled : DEFAULTS.enabled,
    hours: Math.min(168, Math.max(1, hours)),
    kinds: [...new Set(kinds)],
    perIpDay: Math.min(1000, Math.max(1, perIpDay)),
  };
}

function publicSettings(s) {
  return { enabled: s.enabled, hours: s.hours, kinds: s.kinds };
}

function trialOf(row) {
  return { item: row.item, startedAt: row.started_at, endsAt: row.ends_at, converted: row.converted_at != null };
}

/** Per-address daily cap, keyed on a code that changes every day. */
async function allowed(request, env, perDay) {
  const ip = request.headers.get('cf-connecting-ip') ?? 'unknown';
  const day = today();
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(`${day}|${ip}|${env.ADMIN_TOKEN ?? ''}`));
  const code = [...new Uint8Array(digest)].slice(0, 12).map((b) => b.toString(16).padStart(2, '0')).join('');
  const row = await env.DB.prepare('SELECT count FROM throttle WHERE code = ? AND day = ?').bind(code, day).first();
  if ((row?.count ?? 0) >= perDay) return false;
  await env.DB.prepare(
    'INSERT INTO throttle (code, day, count) VALUES (?, ?, 1) ON CONFLICT(code) DO UPDATE SET count = count + 1, day = excluded.day',
  ).bind(code, day).run();
  return true;
}

function isAdmin(request, env) {
  const token = env.ADMIN_TOKEN;
  return !!token && request.headers.get('authorization') === `Bearer ${token}`;
}

function today() {
  return new Date().toISOString().slice(0, 10);
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  });
}
