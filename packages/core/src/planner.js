import { GAMES, SKILLS, byId } from './catalog.js';

const WARMUP = 'breath-orb';

function leastRecent(pool, lastPlayed) {
  return pool
    .slice()
    .sort((a, b) => (lastPlayed[a.id] || '').localeCompare(lastPlayed[b.id] || '') || a.id.localeCompare(b.id))[0];
}

/**
 * Daily session: Breath Orb warm-up, then 3 games:
 * 1) a game for the weakest skill, 2) a favorite (or the opposite kind for variety),
 * 3) one calm game. Quick Look is scheduled when it has been 2+ days since last play.
 * @param {{scores?: Record<string, number>, favorites?: string[], lastPlayed?: Record<string,string>, today?: string, quickLookDaysAgo?: number}} state
 */
export function planSession(state = {}) {
  const { scores = {}, favorites = [], lastPlayed = {}, today = '', quickLookDaysAgo = 99 } = state;
  const chosen = [];
  const free = (g) => !chosen.includes(g.id) && g.id !== WARMUP && lastPlayed[g.id] !== today;

  const trainable = SKILLS.filter((s) => s !== 'calm');
  const weakest = trainable.slice().sort((a, b) => (scores[a] ?? 0) - (scores[b] ?? 0) || a.localeCompare(b))[0];

  if (quickLookDaysAgo >= 2 && free(byId('quick-look'))) chosen.push('quick-look');

  if (chosen.length === 0) {
    const g = leastRecent(GAMES.filter((x) => x.skill === weakest && free(x)), lastPlayed);
    if (g) chosen.push(g.id);
  }

  const fav = favorites.map(byId).find((g) => g && free(g));
  if (fav) chosen.push(fav.id);
  else {
    const firstKind = byId(chosen[0])?.kind;
    const pool = GAMES.filter((x) => x.skill !== 'calm' && free(x) && x.kind !== firstKind);
    const g = leastRecent(pool.length ? pool : GAMES.filter((x) => x.skill !== 'calm' && free(x)), lastPlayed);
    if (g) chosen.push(g.id);
  }

  const calm = leastRecent(GAMES.filter((x) => x.skill === 'calm' && free(x)), lastPlayed);
  if (calm) chosen.push(calm.id);

  return { warmup: WARMUP, games: chosen };
}
