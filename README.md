# J'Donuts (Flutter code test)

## Run
```bash
./setup.sh          # creates android/ios, adds packages, generates l10n, runs tests
flutter run
```

## Versions
Fill in from `flutter --version` (Flutter / Dart).

## Architecture
Feature-first, three layers (presentation / domain / data). Domain is pure Dart.
```
lib/core      theme, motion, result, router, db, network
lib/features  auth, home, product, rewards
lib/l10n      ARB files (gen-l10n)
```

## State management
Riverpod: (explain your choice)

## Offline strategy
Drift is the single source of truth; seeded from assets/seed; refresh writes into the DB.

## Fake OTP
`123456`

## Animations built
(list)

## Known gaps
(list)

## Time spent
(hours)
