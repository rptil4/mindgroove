import test from 'node:test';
import assert from 'node:assert/strict';
import { mulberry32, hashString, shuffle } from '../src/rng.js';

test('same seed gives same sequence', () => {
  const a = mulberry32(hashString('x'));
  const b = mulberry32(hashString('x'));
  for (let i = 0; i < 20; i++) assert.equal(a(), b());
});
test('values are in [0,1)', () => {
  const r = mulberry32(1);
  for (let i = 0; i < 1000; i++) { const v = r(); assert.ok(v >= 0 && v < 1); }
});
test('shuffle keeps all items', () => {
  const out = shuffle([1, 2, 3, 4, 5], mulberry32(7));
  assert.deepEqual(out.slice().sort(), [1, 2, 3, 4, 5]);
});
