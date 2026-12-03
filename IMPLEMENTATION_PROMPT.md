# Implementation prompt (paste into Claude Code / your AI coding tool)

You are a senior Flutter engineer. Continue the existing project in this folder (`jdonuts_app`). It is a scaffold for the "J'Donuts" Senior Flutter code test. Read `README.md`, `pubspec.yaml`, `lib/core/**` and `lib/features/auth/domain/**` first, and keep the conventions already there.

## Hard rules (a break in any of these fails the test)
1. The app must build from the README steps and never crash in the main flow.
2. No data hard-coded in widgets. All data comes from the local database.
3. No hard-coded colours, spacing or durations in widgets: use `AppColors`, `AppSpacing`, `AppTypography`, `AppMotion`.
4. Domain layer has no `package:flutter` imports.
5. Never commit anything from `design/` (client screenshots).
6. Every user-visible string goes into `lib/l10n/app_en.arb` (add `app_my.arb` for Burmese at the end).
7. Functions around 20 lines, files around 300 lines, no magic numbers, no swallowed exceptions (return `Result<T>` with a typed `Failure`).
8. `flutter analyze` must stay clean and all tests must pass after every step. Make a small git commit after each step.

## Stack (already chosen, don't change)
Riverpod (state + DI, no services created in widgets), go_router (auth redirect guard, `/product/:id`), Drift (SQLite, versioned migrations, seeded from `assets/seed/*.json`), flutter_secure_storage (session), cached_network_image, connectivity_plus plus a real reachability check, intl + gen-l10n, shimmer, mocktail. Models: Dart 3 sealed classes/records/immutable classes (no codegen needed besides Drift).

## Product summary
10 screens: Onboarding, Phone, OTP, Name, Date of birth, Welcome, Home, Product detail, Rewards (+ placeholder tabs). Registration: Phone, OTP, Name, DOB, Welcome, Home. Login: Phone, OTP, Home (unregistered number shows an inline message with a link to register). Relaunch while logged in opens Home. Settings tab has a **Log out** row.

## Work in these steps (finish and verify each before the next)

### Step 1: Core and auth data
- `FakeAuthRepository implements AuthRepository` (waits `fakeNetworkDelay`, stores users in Drift or secure storage, OTP `123456`, 3 wrong codes lock until Resend). Session token via `flutter_secure_storage` behind a `SessionStore` interface.
- Riverpod providers for the repository, session, and `GoRouter` redirect guard (logged out -> `/onboarding`, logged in -> `/home`; refresh on login/logout).
- Use cases: send OTP, verify OTP, register, log in, log out, restore session.
- Unit tests with mocktail for the use cases.

### Step 2: Shared UI kit (match the design)
Build reusable widgets from the design tokens: `PrimaryButton` (scale on press, morphs to loading, ignores double tap), `AppTextField` (animated focus/error states, inline error), `RegistrationScaffold` (gradient, back arrow, progress ring), `ProgressRing` (animates 25/50/75/100% then morphs into a check), `OtpInput` (6 boxes, auto-advance, backspace back, paste fills all, numeric keyboard, `AutofillHints.oneTimeCode`, shake and clear on error), `ProductTile` (discount badge, Hero image), `OfflineBanner`, skeleton/shimmer widgets, `SectionHeader`, and a placeholder bottom sheet for Google/Apple/Facebook/Terms/Privacy.
Respect `MediaQuery.disableAnimationsOf` through `AppMotion.resolve`. Support text scale up to 1.3 and 4.7"-6.9" portrait screens with no overflow.

### Step 3: Screens 1-6 (Task 1)
Onboarding (donut circles drift in, staggered title/buttons), Phone (+95 prefix, `validatePhone`, Continue disabled until valid, error on focus loss), OTP (resend countdown from 5:00, Resend active at 0:00 and restarts), Name, Date of birth (month/day/year, `validateDateOfBirth`, `minimumAgeYears`), shared-axis transitions between steps, back keeps entered data. Add widget tests for phone, OTP, name and DOB validation behaviour.

### Step 4: Offline data layer (Task 2)
- Drift tables: members, products, banners, shops, challenges, cart items (bonus). `MigrationStrategy` with `schemaVersion` and `onUpgrade`.
- `DatabaseSeeder`: on first launch, if tables are empty, load `assets/seed/*.json` in one transaction.
- Repositories expose `Stream`s from Drift `watch()`. The UI reads only the DB. A `refresh()` writes into the DB when online (no server is required: mock refresh is fine, or add the optional `/v1` mock server with a `{data,error,meta}` envelope and Dio interceptors).
- `ConnectivityService` = connectivity_plus + real reachability check. Show `OfflineBanner` while offline; refresh on reconnect and on pull-to-refresh.
- Images: `cached_network_image` with placeholder and error widgets; seed images from `assets/images`.
- ONE member record feeds Home and Rewards (Home and Rewards mock-ups disagree; document this in the README).

### Step 5: Welcome, Home, Product detail (Task 2)
- Welcome: tiles slide in staggered, then title fades up.
- Home: member header (photo, tier, points to next tier, bell with count), auto-playing banner carousel, horizontal Seasonal specials / Popular / Order again with discount badges from data, "4 J'Donut shops near you" cards (display only), skeletons while loading, per-section empty and error states, staggered section entrance, bottom nav with sliding pill (Home and Reward work, others placeholder; Settings has Log out).
- Product detail at `/product/:id`: Hero image, code, name, price formatted `3,200 MMK`, New badge from data, description under "What's this?", quantity stepper (min 1, animated number), Add to cart with live total and visual feedback.

### Step 6: Rewards (Task 3)
Read member and challenges from the same DB. Use `CustomPainter` for all of:
- Points ring sweeping 0 -> progress while the total counts up to 680,000 (same animation value).
- Tier ladder: Silver/Gold/Platinum appear in order, current tier highlighted, connector line fills to progress.
- Tabs "Eat more earn more" / "Gift" with a moving indicator and a card list transition.
- Challenge cards enter staggered; donut colours in by quarters (1/4, 4/4); coffee arc fills to 9/12; Earn button active with an attention pulse at 4/4, grey otherwise, press feedback only.
- "Rewards (3)" badge pops in. Bottom-nav pill slides between Home and Reward.
Use one `AnimationController` with `Interval`s, dispose everything, use `RepaintBoundary` around painters, keep 60 fps in profile mode.

### Step 7: Tests, docs, delivery
- Widget tests: login and registration validation. One `integration_test`: Register -> Home -> Product detail.
- Fill in `README.md`: how to run, Flutter/Dart versions, architecture and folder map, Riverpod rationale, offline strategy, animations built, fake OTP `123456`, known gaps, time spent.
- Commands to verify: `flutter analyze`, `flutter test`, `flutter test integration_test`, `flutter build apk --release`, `flutter build ios --simulator`.

## How to respond
For each step: (1) list the files you will create or change, (2) implement, (3) run analyze and tests, (4) show the commit message. Ask me only when something blocks you; otherwise make a reasonable assumption and note it in the README under "Known gaps".
