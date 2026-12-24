import test from 'node:test';
import assert from 'node:assert/strict';
import { QuickLookSession, makeTrial, scoreTrial } from '../src/quickLook.js';
import { mulberry32 } from '../src/rng.js';

test('trials stay in range', () => {
  const rng = mulberry32(3);
  for (let i = 0; i < 200; i++) {
    const t = makeTrial(rng);
    assert.ok(t.spot >= 0 && t.spot < 8);
    assert.ok(['car', 'truck'].includes(t.center));
  }
});

test('a trial is correct only when both answers are right', () => {
  const t = { center: 'car', spot: 3 };
  assert.equal(scoreTrial(t, { center: 'car', spot: 3 }).correct, true);
  assert.equal(scoreTrial(t, { center: 'truck', spot: 3 }).correct, false);
  assert.equal(scoreTrial(t, { center: 'car', spot: 4 }).correct, false);
});

test('flash time shortens after streaks of correct answers', () => {
  const s = new QuickLookSession({ rng: mulberry32(9) });
  const first = s.next().flashMs;
  for (let i = 0; i < 6; i++) {
    const { trial } = s.current ?? s.next();
    s.answer({ center: trial.center, spot: trial.spot });
    s.next();
  }
  assert.ok(s.next().flashMs < first);
  assert.equal(s.summary().accuracy, 1);
});

test('answer before next throws', () => {
  const s = new QuickLookSession({ rng: mulberry32(1) });
  assert.throws(() => s.answer({ center: 'car', spot: 0 }));
});
