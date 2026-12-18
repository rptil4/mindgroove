# Mindgrove

Grow your mind. Calm your day.

Mindgrove is a level-based brain-training and calming game app. Every session grows a small floating grove, and the app gives free progress analytics (a six-skill Mind Radar).

## Repo layout

| Path | What it is |
|---|---|
| `packages/core` | Game engine in plain JavaScript (no dependencies): seeded random numbers, adaptive difficulty, Daily Grid puzzle generator, Quick Look trials, daily session planner, analytics. Fully unit tested. |
| `app/` | Mobile app (to be scaffolded, see `app/README.md`). It will import `packages/core`. |
| `docs/` | Build plan, game specs, monetization and wellbeing guardrails. |
| `design/` | Design tokens (colors) shared by the app and the design files. |

## Quick start

```bash
npm test
```

Requires Node 20 or newer. No install step is needed for the core package.

## Principles

- Calm first: no ads during play or in Calm mode, forgiving streaks, session caps.
- Honest claims: we say "supports focus and mental sharpness", never medical claims.
- Local-first: progress data stays on the device unless the user opts in to sync.
- Classic mechanics, original names and art. Do not use other games' names or assets.
