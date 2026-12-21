import test from 'node:test';
import assert from 'node:assert/strict';
import { rowOf, startTime, tokensOf, WINDOW_MS } from './logic.js';

test('startTime stays inside the 30-day window', () => {
  const now = 1_800_000_000_000;
  assert.equal(startTime(undefined, now), now - WINDOW_MS + 60_000);
  assert.equal(startTime(0, now), now - WINDOW_MS + 60_000);
  assert.equal(startTime(now - 1000, now), now - 1000 - 3_600_000);
});

test('rowOf maps codes and rejects incomplete records', () => {
  const r = rowOf({
    orderId: 'GPA.1',
    purchaseToken: 'tok-1234567890',
    purchaseTimeMillis: '100',
    voidedTimeMillis: '200',
    voidedSource: 2,
    voidedReason: 7,
  });
  assert.deepEqual(r, {
    orderId: 'GPA.1',
    token: 'tok-1234567890',
    purchasedAt: 100,
    voidedAt: 200,
    source: 'google',
    reason: 'chargeback',
  });
  assert.equal(rowOf({ orderId: 'GPA.2' }), null);
  assert.equal(rowOf(null), null);
});

test('tokensOf keeps strings, dedupes and caps', () => {
  assert.deepEqual(tokensOf({ tokens: ['a', 'tok-1234567890', 'tok-1234567890', 5] }), ['tok-1234567890']);
  assert.equal(tokensOf({ tokens: Array.from({ length: 80 }, (_, i) => `token-${i}-xxxxx`) }).length, 50);
  assert.deepEqual(tokensOf({}), []);
});
