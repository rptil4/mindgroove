export const SKILLS = ['memory', 'focus', 'speed', 'logic', 'language', 'calm'];

/** kind: "classic" (familiar mechanic, our own art) or "original". */
export const GAMES = [
  { id: 'daily-grid', name: 'Daily Grid', kind: 'classic', skill: 'logic' },
  { id: 'rule-grid', name: 'Rule Grid', kind: 'classic', skill: 'logic' },
  { id: 'trail-link', name: 'Trail Link', kind: 'classic', skill: 'logic' },
  { id: 'tile-fit', name: 'Tile Fit', kind: 'classic', skill: 'logic' },
  { id: 'sort-streams', name: 'Sort Streams', kind: 'classic', skill: 'calm' },
  { id: 'pair-match', name: 'Pair Match', kind: 'classic', skill: 'memory' },
  { id: 'pattern-pulse', name: 'Pattern Pulse', kind: 'classic', skill: 'memory' },
  { id: 'word-trail', name: 'Word Trail', kind: 'classic', skill: 'language' },
  { id: 'color-clash', name: 'Color Clash', kind: 'classic', skill: 'focus' },
  { id: 'grid-glow', name: 'Grid Glow', kind: 'classic', skill: 'focus' },
  { id: 'quick-look', name: 'Quick Look', kind: 'original', skill: 'speed' },
  { id: 'orbit-focus', name: 'Orbit Focus', kind: 'original', skill: 'focus' },
  { id: 'echo-stones', name: 'Echo Stones', kind: 'original', skill: 'memory' },
  { id: 'rule-switch', name: 'Rule Switch', kind: 'original', skill: 'focus' },
  { id: 'shift-paths', name: 'Shift Paths', kind: 'original', skill: 'logic' },
  { id: 'sand-trace', name: 'Sand Trace', kind: 'original', skill: 'calm' },
  { id: 'breath-orb', name: 'Breath Orb', kind: 'original', skill: 'calm' },
];

export const byId = (id) => GAMES.find((g) => g.id === id);
