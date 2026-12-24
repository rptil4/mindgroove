import { Staircase } from './adaptive.js';
import { pick } from './rng.js';

export const SPOTS = 8;
export const CENTERS = ['car', 'truck'];

/** One trial: a center object and the spot (0 to 7) where the star appears. */
export function makeTrial(rng, { spots = SPOTS } = {}) {
  return { center: pick(CENTERS, rng), spot: Math.floor(rng() * spots) };
}

export function scoreTrial(trial, answer) {
  const centerCorrect = answer.center === trial.center;
  const spotCorrect = answer.spot === trial.spot;
  return { centerCorrect, spotCorrect, correct: centerCorrect && spotCorrect };
}

/** A Quick Look session: flash time adapts with a 3-down, 1-up staircase. */
export class QuickLookSession {
  constructor({ rng, spots = SPOTS, staircase = new Staircase() }) {
    this.rng = rng;
    this.spots = spots;
    this.staircase = staircase;
    this.trials = [];
    this.current = null;
  }

  next() {
    this.current = {
      trial: makeTrial(this.rng, { spots: this.spots }),
      flashMs: Math.round(this.staircase.value),
    };
    return this.current;
  }

  answer(answer) {
    if (!this.current) throw new Error('Call next() before answer()');
    const result = scoreTrial(this.current.trial, answer);
    this.staircase.record(result.correct);
    this.trials.push({ ...this.current, ...result });
    this.current = null;
    return result;
  }

  summary() {
    const n = this.trials.length;
    const right = this.trials.filter((t) => t.correct).length;
    return {
      trials: n,
      accuracy: n ? right / n : 0,
      thresholdMs: Math.round(this.staircase.estimate()),
    };
  }
}
