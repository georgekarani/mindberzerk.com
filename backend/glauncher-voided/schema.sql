-- G Launcher voided purchases: refunds, chargebacks and revocations, as Play
-- reports them. Purchase tokens are stored as SHA-256 only; the raw token is
-- never kept.
--
-- Safe to run again: every statement is idempotent.

CREATE TABLE IF NOT EXISTS voided (
  order_id       TEXT PRIMARY KEY,
  token_hash     TEXT NOT NULL,
  purchased_at   INTEGER NOT NULL,
  voided_at      INTEGER NOT NULL,
  source         TEXT NOT NULL,
  reason         TEXT NOT NULL,
  seen_at        INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS voided_token ON voided (token_hash);
CREATE INDEX IF NOT EXISTS voided_at ON voided (voided_at);

CREATE TABLE IF NOT EXISTS sync (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
