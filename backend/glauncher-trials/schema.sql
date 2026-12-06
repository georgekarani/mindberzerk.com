-- G Launcher trials: one free day of one paid item, once per phone.
-- `device` is a SHA-256 the phone computes from its Android ID and an app
-- salt; the raw ID never leaves the phone. No IP addresses are stored.
CREATE TABLE IF NOT EXISTS trials (
  device       TEXT PRIMARY KEY,
  item         TEXT NOT NULL,
  started_at   INTEGER NOT NULL,
  ends_at      INTEGER NOT NULL,
  converted_at INTEGER
);
CREATE INDEX IF NOT EXISTS trials_started ON trials (started_at);
CREATE INDEX IF NOT EXISTS trials_item ON trials (item);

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
