-- G Launcher trials: one free trial per phone FOR EACH KIND, ever.
-- Kinds today: 'studio' (a Studio icon style) and 'distro' (a paid distro).
-- `device` is a SHA-256 the phone computes from its Android ID and an app
-- salt; the raw ID never leaves the phone. No IP addresses are stored.
--
-- Safe to run again: every statement is idempotent.

CREATE TABLE IF NOT EXISTS trials2 (
  device       TEXT NOT NULL,
  kind         TEXT NOT NULL,
  item         TEXT NOT NULL,
  started_at   INTEGER NOT NULL,
  ends_at      INTEGER NOT NULL,
  converted_at INTEGER,
  PRIMARY KEY (device, kind)
);
CREATE INDEX IF NOT EXISTS trials2_started ON trials2 (started_at);
CREATE INDEX IF NOT EXISTS trials2_item ON trials2 (item);

-- v1 kept one trial per phone in total. Created empty on a fresh install so
-- the copy below always has a source; on an existing install it carries the
-- trials already given into the per-kind table, once (OR IGNORE).
CREATE TABLE IF NOT EXISTS trials (
  device       TEXT PRIMARY KEY,
  item         TEXT NOT NULL,
  started_at   INTEGER NOT NULL,
  ends_at      INTEGER NOT NULL,
  converted_at INTEGER
);
INSERT OR IGNORE INTO trials2 (device, kind, item, started_at, ends_at, converted_at)
  SELECT device, substr(item, 1, instr(item, ':') - 1), item, started_at, ends_at, converted_at
  FROM trials WHERE instr(item, ':') > 1;

-- What kind of phone a trial came from, for the panel: model, Android
-- version and app version. Nothing that identifies a person.
CREATE TABLE IF NOT EXISTS trial_devices (
  device  TEXT PRIMARY KEY,
  model   TEXT,
  os      TEXT,
  app     TEXT,
  seen_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS settings (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

-- New trials per scrambled address per day, cleared by the daily job.
CREATE TABLE IF NOT EXISTS throttle (
  code  TEXT PRIMARY KEY,
  day   TEXT NOT NULL,
  count INTEGER NOT NULL
);
