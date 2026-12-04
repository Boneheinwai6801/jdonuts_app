# J'Donuts

A Flutter customer-app prototype with fake phone authentication, a locally seeded catalog, and an animated Rewards screen.

## Run

Requires Flutter 3.50.0 and Dart 3.14.0. From the project directory:

```sh
flutter pub get
flutter gen-l10n
dart run build_runner build
flutter run
```

The fake OTP is **123456**. Register a phone number first, then use the same number to log in. Three incorrect OTP attempts lock verification until Resend becomes available after five minutes. Log out from Settings.

## Architecture

`lib/core` contains design tokens, shared controls, routing, connectivity and the Drift database. `lib/features/auth` separates the repository contract and validators from secure-storage and presentation code. `lib/features/catalog` contains Home and product detail; `lib/features/rewards` contains Rewards. Localized UI strings are in `lib/l10n`, and initial data is in `assets/seed`.

Riverpod provides dependencies and database streams, allowing repositories and connectivity to be replaced in tests. go_router refreshes its guard when the session changes. Authentication users and sessions are stored in secure storage. The catalog is read from Drift; the seed files are inserted in a transaction on first use. Versioned catalog updates preserve existing member and cart data and remove references to retired product photo assets. A mock refresh reapplies catalog seed data on pull-to-refresh and connectivity recovery while preserving the member record. The connectivity check combines network interface status with an HTTP reachability check.

Home and Rewards read the same membership data from Drift. Home and Settings display the signed-in account name, and Settings also shows the saved phone number. Settings stores the English or Burmese preference locally. Product photos load from the catalog URLs through CachedNetworkImage. Previously downloaded photos can be served from the disk cache, and unavailable photos show a placeholder.

## Verification

```sh
flutter analyze
flutter test
flutter test integration_test
flutter build apk --release
flutter build ios --simulator
```

The unit and widget suite has 37 passing tests. The integration test exercises registration, Home, and product detail. An earlier revision passed on a connected Android 16 device. This revision still needs a device integration run, an airplane-mode recording, and fresh Android release and iOS Simulator builds.

## Animations

Onboarding and Welcome animate their content on entry. Registration screens slide and fade, the progress ring changes to a check, and incorrect OTP input shakes. Home sections enter in order, the banner carousel advances automatically, and the feed scrolls past the hero at a different rate. Product images use Hero transitions, quantity changes animate, and the bottom navigation pill slides between selected destinations.

Rewards animates the points count and ring, staggers challenge cards, and pulses completed challenges. Donut and coffee artwork show challenge progress. Reduce Motion skips route and image transitions, pauses the carousel, replaces animated loading feedback with static indicators, and shows Rewards at its final points value.

## Known gaps

- Catalog data is available offline. A fresh install in airplane mode shows placeholders for product photos because the bundled product photos were removed. Some products have no online photo URL. The storefront photo is a generic online sample, and product codes and some prices remain prototype data.
- Layout and artwork are approximations of the client mock-ups. The Rewards tier ladder and tab indicator are static, and profile-mode frame rate has not been measured.
- The OTP control displays six boxes backed by one text field. It supports numeric entry, backspace, paste, autofill, clearing and error shake, but does not use six independently focusable fields.
- Social, legal, Menu and Wallet actions show placeholder sheets; they are not integrations.
- Burmese localization has not been professionally reviewed; some platform control labels use an English fallback.
- The reachability check uses Google's 204 endpoint, which may be unavailable in some networks. Refresh is a local mock, not a server sync.
- Session restoration and refresh failures need more complete user-facing handling.
- Small-screen Home and Rewards widget tests cover 1.3 text scaling. Broader accessibility and screen-size coverage, and the integration flow on iOS, still need verification on target devices.

## Time spent

Not tracked.
