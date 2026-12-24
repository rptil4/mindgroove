import test from 'node:test';
import assert from 'node:assert/strict';
import { radarScores, weeklyStory } from '../src/analytics.js';

const DAY = 86400000;
const now = Date.UTC(2026, 11, 18);

test('radar compares this week with the previous 30 days', () => {
  const sessions = [
    { skill: 'focus', score: 0.5, ts: now - 20 * DAY },
    { skill: 'focus', score: 0.9, ts: now - 1 * DAY },
    { skill: 'memory', score: 0.7, ts: now - 2 * DAY },
  ];
  const r = radarScores(sessions, { now });
  const focus = r.find((x) => x.skill === 'focus');
  assert.equal(Math.round(focus.current), 90);
  assert.equal(Math.round(focus.delta), 40);
  assert.equal(r.find((x) => x.skill === 'memory').delta, null);
  assert.equal(r.find((x) => x.skill === 'speed').current, null);
});

test('weekly story highlights the biggest gain', () => {
  const r = radarScores([
    { skill: 'focus', score: 0.5, ts: now - 20 * DAY },
    { skill: 'focus', score: 0.9, ts: now - DAY },
    { skill: 'memory', score: 0.4, ts: now - DAY },
  ], { now });
  assert.match(weeklyStory(r), /focus is up 40/);
  assert.match(weeklyStory([]), /Play a few sessions/);
});
