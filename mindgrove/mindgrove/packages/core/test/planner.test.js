import test from 'node:test';
import assert from 'node:assert/strict';
import { planSession } from '../src/planner.js';
import { byId } from '../src/catalog.js';

test('plan has a warm-up, three distinct games and one calm game', () => {
  const plan = planSession({ scores: { memory: 80, focus: 70, speed: 60, logic: 75, language: 40 }, today: '2026-12-18' });
  assert.equal(plan.warmup, 'breath-orb');
  assert.equal(plan.games.length, 3);
  assert.equal(new Set(plan.games).size, 3);
  assert.equal(byId(plan.games.at(-1)).skill, 'calm');
});

test('weakest skill is trained first', () => {
  const plan = planSession({ scores: { memory: 80, focus: 70, speed: 60, logic: 75, language: 40 }, quickLookDaysAgo: 0 });
  assert.equal(byId(plan.games[0]).skill, 'language');
});

test('quick look is scheduled after two days away', () => {
  const plan = planSession({ scores: { memory: 10 }, quickLookDaysAgo: 3 });
  assert.equal(plan.games[0], 'quick-look');
});

test('favorites are used and games already played today are skipped', () => {
  const plan = planSession({ favorites: ['pair-match', 'echo-stones'], lastPlayed: { 'pair-match': '2026-12-18' }, today: '2026-12-18', quickLookDaysAgo: 0 });
  assert.ok(!plan.games.includes('pair-match'));
});
