/**
 * Adaptive difficulty.
 * - nextLevel: level-based games. Step up at high accuracy, step down at low accuracy.
 * - Staircase: continuous values such as flash time (3-down, 1-up rule), which
 *   settles near 79% correct, inside the 75 to 85% flow target.
 */
export function nextLevel(level, accuracy, { min = 1, max = 50, up = 0.9, down = 0.65 } = {}) {
  if (accuracy >= up) return Math.min(max, level + 1);
  if (accuracy < down) return Math.max(min, level - 1);
  return level;
}

export class Staircase {
  constructor({ start = 300, min = 17, max = 600, factor = 0.85, streak = 3 } = {}) {
    this.value = start;
    this.min = min;
    this.max = max;
    this.factor = factor;
    this.streak = streak;
    this.run = 0;
    this.lastDir = 0;
    this.history = [];
    this.reversals = [];
  }

  /** Record one trial result. Returns the next value to use. */
  record(correct) {
    this.history.push({ value: this.value, correct });
    let dir = 0;
    if (correct) {
      this.run++;
      if (this.run >= this.streak) {
        this.run = 0;
        this.value = Math.max(this.min, this.value * this.factor);
        dir = -1;
      }
    } else {
      this.run = 0;
      this.value = Math.min(this.max, this.value / this.factor);
      dir = 1;
    }
    if (dir !== 0) {
      if (this.lastDir !== 0 && dir !== this.lastDir) this.reversals.push(this.value);
      this.lastDir = dir;
    }
    return this.value;
  }

  /** Threshold estimate: mean of the last n reversal values. */
  estimate(n = 6) {
    const r = this.reversals.slice(-n);
    return r.length ? r.reduce((a, b) => a + b, 0) / r.length : this.value;
  }

  accuracy(last = Infinity) {
    const h = this.history.slice(-last);
    return h.length ? h.filter((x) => x.correct).length / h.length : 0;
  }
}
