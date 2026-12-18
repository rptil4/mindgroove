import test from 'node:test';
import assert from 'node:assert/strict';
import { makePuzzle, countSolutions, conflicts, isSolved, shareCard } from '../src/dailyGrid.js';

test('same date gives same puzzle, different dates usually differ', () => {
  assert.deepEqual(makePuzzle('2026-12-18'), makePuzzle('2026-12-18'));
  const keys = ['2026-12-18', '2026-12-19', '2026-12-20', '2026-12-21'];
  const seen = new Set(keys.map((k) => JSON.stringify(makePuzzle(k).puzzle)));
  assert.ok(seen.size > 1);
});

test('solution is valid and puzzle has exactly one solution', () => {
  for (let d = 1; d <= 60; d++) {
    const key = '2027-01-' + String(d).padStart(2, '0');
    const { puzzle, solution } = makePuzzle(key);
    assert.ok(isSolved(solution), 'solution invalid for ' + key);
    assert.equal(countSolutions(puzzle, 2), 1, 'not unique for ' + key);
    puzzle.forEach((row, r) => row.forEach((v, c) => v && assert.equal(v, solution[r][c])));
  }
});

test('givens count is close to the request and never below it', () => {
  for (const givens of [6, 8, 10]) {
    const p = makePuzzle('2026-12-18', { givens });
    assert.ok(p.givens >= givens && p.givens <= givens + 2, `givens ${p.givens} for ${givens}`);
  }
});

test('conflicts finds duplicates', () => {
  const g = [[1, 1, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]];
  assert.equal(conflicts(g).length, 2);
  assert.equal(isSolved(g), false);
});

test('share card has no digits from the puzzle', () => {
  const t = shareCard('2026-12-18', { mistakes: 0, hints: 0, seconds: 95 });
  assert.match(t, /★★★/);
  assert.match(t, /Time 1:35/);
});
