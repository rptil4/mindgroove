# Game specs

See `packages/core/src/catalog.js` for the full list (classic and original games, each mapped to one skill).

## Daily Grid
- 4x4 number puzzle (digits 1 to 4), same puzzle for everyone each day, generated from the date (`makePuzzle("YYYY-MM-DD")`).
- Always has exactly one solution (checked by `countSolutions`).
- Spoiler-free share card from `shareCard`.
- Later: 6x6 and 9x9.

## Quick Look
- A center object (car or truck) and a star flash briefly; the player answers both.
- Flash time adapts with a 3-down, 1-up staircase (`Staircase`), which settles near 79% correct.
- Plan to schedule it 2 to 3 times a week. Use original visuals and timing; do not copy any existing product's exact exercise.
- Background: a large randomized trial in adults over 65 linked adaptive visual speed training with lower dementia risk over 20 years, only with booster sessions. Mindgrove makes no dementia or prevention claims.

## Level-based games
`nextLevel(level, accuracy)` steps up at 90% or more, down below 65%, otherwise stays.

## Calm games
Breath Orb and Sand Trace have no timers and no scores. Ads never appear here.
