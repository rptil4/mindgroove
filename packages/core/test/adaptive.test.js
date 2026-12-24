import test from 'node:test';
import assert from 'node:assert/strict';
import { nextLevel, Staircase } from '../src/adaptive.js';
import { mulberry32 } from '../src/rng.js';

test('nextLevel steps up, down or stays', () => {
  assert.equal(nextLevel(5, 0.95), 6);
  assert.equal(nextLevel(5, 0.8), 5);
  assert.equal(nextLevel(5, 0.5), 4);
  assert.equal(nextLevel(1, 0.1), 1);
  assert.equal(nextLevel(50, 1), 50);
});

test('staircase settles near the flow target against a simulated player', () => {
  const rng = mulberry32(2026);
  const threshold = 100; // ms at which this player is about 50% between chance and perfect
  const guess = 1 / 16;
  const p = (d) => guess + (1 - guess) / (1 + Math.exp(-4 * (Math.log(d) - Math.log(threshold))));
  const s = new Staircase({ start: 400 });
  for (let i = 0; i < 800; i++) s.record(rng() < p(s.value));
  const acc = s.accuracy(400);
  assert.ok(acc > 0.7 && acc < 0.88, 'accuracy was ' + acc);
  assert.ok(s.estimate() > 30 && s.estimate() < 300, 'estimate was ' + s.estimate());
});

test('staircase respects min and max', () => {
  const s = new Staircase({ start: 20, min: 17, max: 30 });
  for (let i = 0; i < 50; i++) s.record(true);
  assert.ok(s.value >= 17);
  for (let i = 0; i < 50; i++) s.record(false);
  assert.ok(s.value <= 30);
});
