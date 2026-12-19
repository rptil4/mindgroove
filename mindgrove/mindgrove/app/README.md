# Mindgrove Flutter app

This directory contains the first Flutter client foundation, following the supplied Mindgrove screen designs and the Flutter approach used by Project Atlas.

## Run locally

Install Flutter with Dart 3.9 or newer, then run:

```bash
cd mindgrove/mindgrove/app
flutter pub get
flutter analyze
flutter test
flutter run
```

## Included screens

- Welcome and preference onboarding
- Grove home with streak, drops and daily-session card
- Meadow Island level map
- Mind Insights radar chart and weekly summary
- Calm breathing screen with selectable modes and an animated orb
- Game library, Pattern Pulse interaction, result summary and Plus preview

## Architecture

- Flutter is the mobile UI framework, matching Project Atlas.
- The existing dependency-free JavaScript engine remains in `../packages/core`; this app foundation does not replace or modify it.
- The Pattern Pulse interaction is a UI prototype. Production rules, deterministic puzzles, scoring and adaptive planning must call the tested core package through an explicit bridge/API, not be duplicated in widgets.
- Local-first progress persistence, Firebase authentication/messaging, and a Spring Boot + PostgreSQL API hosted on Railway are planned integration layers. They are not wired in this UI foundation because this repository does not yet contain Firebase project configuration, credentials, backend API contracts or deployment secrets.
- Subscription checkout is a placeholder until Google Play Billing and product IDs are configured.

## Design

The palette and rounded-card direction follow `../design/tokens.json`. Island artwork is drawn with Flutter widgets and Material icons, avoiding external image/font licensing dependencies in this first pass.
