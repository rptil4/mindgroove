# Mindgrove

Grow your mind. Calm your day.

Mindgrove is a level-based brain-training and calming game app. Every session grows a small floating grove, and the app gives free progress analytics (a six-skill Mind Radar).

## Repository layout

| Path | Purpose |
|---|---|
| app/ | Flutter mobile application |
| packages/core/ | Dependency-free JavaScript game engine and tests |
| docs/ | Build plan, game specifications, monetization and wellbeing guardrails |
| design/ | Shared design tokens |
| .github/workflows/ | Continuous integration |

## Quick start

JavaScript core tests (Node 20+):

    npm test

Flutter app (Flutter 3.35.5 or compatible stable release):

    cd app
    flutter pub get
    flutter analyze
    flutter test
    flutter run

## Principles

- Calm first: no ads during play or in Calm mode, forgiving streaks, session caps.
- Honest claims: we say supports focus and mental sharpness, never medical claims.
- Local-first: progress data stays on the device unless the user opts in to sync.
- Classic mechanics, original names and art. Do not use other games' names or assets.
