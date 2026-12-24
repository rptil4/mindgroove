import { SKILLS } from './catalog.js';

const DAY = 86400000;

/**
 * Mind Radar: per skill, the average score (0 to 100) over the last `windowDays`,
 * compared with the 30 days before that.
 * @param {{skill: string, score: number, ts: number}[]} sessions score is 0..1
 */
export function radarScores(sessions, { now = Date.now(), windowDays = 7 } = {}) {
  const avg = (xs) => (xs.length ? (xs.reduce((a, b) => a + b, 0) / xs.length) * 100 : null);
  return SKILLS.map((skill) => {
    const mine = sessions.filter((s) => s.skill === skill);
    const cur = mine.filter((s) => s.ts > now - windowDays * DAY && s.ts <= now).map((s) => s.score);
    const prev = mine.filter((s) => s.ts > now - (windowDays + 30) * DAY && s.ts <= now - windowDays * DAY).map((s) => s.score);
    const current = avg(cur);
    const previous = avg(prev);
    const delta = current !== null && previous !== null ? current - previous : null;
    return { skill, current, previous, delta };
  });
}

/** One friendly line for the weekly story card. */
export function weeklyStory(radar) {
  const gains = radar.filter((r) => r.delta !== null && r.delta >= 5).sort((a, b) => b.delta - a.delta);
  const known = radar.filter((r) => r.current !== null && r.skill !== 'calm');
  const weakest = known.slice().sort((a, b) => a.current - b.current)[0];
  if (gains.length) {
    const top = gains[0];
    return `Your ${top.skill} is up ${Math.round(top.delta)} points this week.` + (weakest ? ` Try a ${weakest.skill} game next.` : '');
  }
  if (weakest) return `Steady week. A ${weakest.skill} game could help balance your radar.`;
  return 'Play a few sessions to see your radar fill in.';
}
