import { mulberry32, hashString, shuffle } from './rng.js';

const BASE = [
  [1, 2, 3, 4],
  [3, 4, 1, 2],
  [2, 1, 4, 3],
  [4, 3, 2, 1],
];

/** A random valid 4x4 grid made by shuffling a base grid in validity-preserving ways. */
export function solvedGrid(rng) {
  const digits = shuffle([1, 2, 3, 4], rng);
  const order = () => {
    const bands = shuffle([0, 1], rng);
    const out = [];
    for (const b of bands) for (const i of shuffle([0, 1], rng)) out.push(b * 2 + i);
    return out;
  };
  const rows = order();
  const cols = order();
  return rows.map((r) => cols.map((c) => digits[BASE[r][c] - 1]));
}

function candidates(grid, r, c) {
  const used = new Set();
  for (let i = 0; i < 4; i++) {
    used.add(grid[r][i]);
    used.add(grid[i][c]);
  }
  const br = r - (r % 2);
  const bc = c - (c % 2);
  for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) used.add(grid[br + i][bc + j]);
  return [1, 2, 3, 4].filter((d) => !used.has(d));
}

/** Count solutions, stopping early at `limit`. */
export function countSolutions(grid, limit = 2) {
  const g = grid.map((row) => row.slice());
  let count = 0;
  (function solve() {
    if (count >= limit) return;
    for (let r = 0; r < 4; r++) {
      for (let c = 0; c < 4; c++) {
        if (g[r][c] === 0) {
          for (const d of candidates(g, r, c)) {
            g[r][c] = d;
            solve();
            g[r][c] = 0;
            if (count >= limit) return;
          }
          return;
        }
      }
    }
    count++;
  })();
  return count;
}

/** The same dateKey (for example "2026-12-18") always gives the same puzzle. */
export function makePuzzle(dateKey, { givens = 8 } = {}) {
  const rng = mulberry32(hashString('mindgrove:daily:' + dateKey));
  const solution = solvedGrid(rng);
  const puzzle = solution.map((row) => row.slice());
  const cells = shuffle([...Array(16).keys()], rng);
  let toRemove = 16 - givens;
  for (const idx of cells) {
    if (toRemove <= 0) break;
    const r = Math.floor(idx / 4);
    const c = idx % 4;
    const keep = puzzle[r][c];
    puzzle[r][c] = 0;
    if (countSolutions(puzzle, 2) === 1) toRemove--;
    else puzzle[r][c] = keep;
  }
  const count = puzzle.flat().filter((v) => v !== 0).length;
  return { key: dateKey, puzzle, solution, givens: count };
}

/** Cells that break a rule (duplicates in a row, column or box). */
export function conflicts(grid) {
  const bad = new Set();
  const mark = (cells) => {
    const seen = new Map();
    for (const [r, c] of cells) {
      const v = grid[r][c];
      if (!v) continue;
      if (seen.has(v)) {
        bad.add(seen.get(v).join(','));
        bad.add(r + ',' + c);
      } else seen.set(v, [r, c]);
    }
  };
  for (let i = 0; i < 4; i++) {
    mark([0, 1, 2, 3].map((j) => [i, j]));
    mark([0, 1, 2, 3].map((j) => [j, i]));
  }
  for (const br of [0, 2]) for (const bc of [0, 2]) {
    mark([[br, bc], [br, bc + 1], [br + 1, bc], [br + 1, bc + 1]]);
  }
  return [...bad].map((s) => s.split(',').map(Number));
}

export function isSolved(grid) {
  return grid.every((row) => row.every((v) => v >= 1 && v <= 4)) && conflicts(grid).length === 0;
}

/** Spoiler-free share text: no digits, only stars and time. */
export function shareCard(dateKey, { mistakes = 0, hints = 0, seconds = 0 } = {}) {
  const stars = mistakes === 0 && hints === 0 ? 3 : mistakes <= 2 ? 2 : 1;
  const m = Math.floor(seconds / 60);
  const s = String(seconds % 60).padStart(2, '0');
  return `Mindgrove Daily Grid ${dateKey}\n${'★'.repeat(stars)}${'☆'.repeat(3 - stars)}\nTime ${m}:${s}`;
}
