# Mindgrove build plan

## Recommended stack

| Area | Choice | Why |
|---|---|---|
| App | React Native with Expo and TypeScript | One codebase for Android first, iOS later; fast iteration; large ecosystem |
| Game rendering | React Native Skia or plain views | Smooth custom visuals for the grove, tiles and breathing orb |
| Game logic | `packages/core` (this repo) | Pure, dependency-free and unit tested; shared by every game |
| Storage | Local-first (SQLite or key-value store) | Progress stays on device; optional cloud sync later with opt-in |
| Purchases | Google Play Billing (a wrapper such as RevenueCat can save time) | Subscriptions, trials, regional pricing |
| Ads | Rewarded ads only, free tier only | Never during play or in Calm mode |
| Crash and analytics | A privacy-respecting provider; events must exclude cognitive data unless the user opts in | Trust is the product |
| CI | GitHub Actions (`.github/workflows/ci.yml`) | Runs core tests on every push |

These are recommendations to confirm, not decisions that have been tested here. The app itself is not scaffolded in this repo yet (see `app/README.md`).

## MVP scope (target 8 to 10 weeks, one small team)

1. Onboarding: welcome, goal picker, daily reminder.
2. Grove home with session progress and streak (forgiving).
3. Daily session flow using `planSession`: Breath Orb, then three games.
4. Games: Daily Grid, Pattern Pulse, Pair Match, Quick Look, Echo Stones, Breath Orb.
5. World map: Meadow and Forest islands, 10 levels each, stars from accuracy.
6. Mind Insights: six-skill radar and weekly story (`radarScores`, `weeklyStory`).
7. Plus subscription with a 7-day trial; free tier keeps core analytics.

## Phases

| Phase | Focus |
|---|---|
| 1 MVP | Scope above |
| 2 | All five islands, Calm tab, cosmetics store, rewarded ads, notifications, Game Library |
| 3 | Friends and co-op, family plan, more languages, wearables for breathing |
| 4 | Company and school dashboards, partnerships |

## Engineering rules

- Game rules and scoring live in `packages/core` with tests. UI never contains scoring logic.
- Daily puzzles are generated from the date key so every player gets the same puzzle without a server.
- Every animation respects the reduced-motion setting; every game works without sound.
- Accessibility: color is never the only signal, large touch targets, screen reader labels, adjustable speed.

## Launch checklist

- Fill in the store listing, privacy policy and Play Console data safety form accurately.
- Check current Google Play policy requirements for subscriptions, ads and target API level before submitting.
- Check trademark, domain and store-name availability for "Mindgrove".
- Review all in-app wording for medical claims: say "supports focus and mental sharpness", never "prevents" or "treats".
- Test the look and feel with a mix of ages and genders.

## Metrics to track (hypotheses to validate)

Install to onboarding complete, first session, D1 / D7 / D30 retention, trial start, trial to paid, churn, average revenue per user.
