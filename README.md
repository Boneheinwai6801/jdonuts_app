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

### Install the submission builds

- **Android** — Install `JDonuts-Android.apk` on a device or emulator, or run `adb install JDonuts-Android.apk`. This is a release build signed with the Android debug key for the code test.
- **iOS Simulator** — Unzip `JDonuts-iOS-Simulator.zip` and drag `Runner.app` onto a booted simulator, or run `xcrun simctl install booted Runner.app`. The app launched on an iPhone 17 Pro simulator running iOS 26.5 on Apple silicon.

## Architecture

`lib/core` contains design tokens, shared controls, routing, connectivity and the Drift database. `lib/features/auth` separates the repository contract and validators from secure-storage and presentation code. `lib/features/catalog` contains Home and product detail; `lib/features/rewards` contains Rewards. Localized UI strings are in `lib/l10n`, and initial data is in `assets/seed`.

Riverpod provides dependencies and database streams, allowing repositories and connectivity to be replaced in tests. go_router refreshes its guard when the session changes. Authentication users and sessions are stored in secure storage. The catalog is read from Drift; the seed files are inserted in a transaction on first use. Versioned catalog updates preserve existing member and cart data and restore bundled image references for existing catalogs. Pull-to-refresh and reconnection both reapply the public catalog seed through one shared refresh operation. Member details, challenge progress, and cart data stay local. The connectivity check combines network interface status with an HTTP reachability check.

Home and Rewards read the same membership data from Drift. Home and Settings display the signed-in account name, and Settings also shows the saved phone number. Settings stores the English or Burmese preference locally. Every seeded product, banner, shop, member, and challenge has bundled artwork. The app displays that artwork while the connection is unknown, offline, or waiting for an online photo. Online photos use CachedNetworkImage. Online-only photos can be read from disk cache without starting a network request.

## Verification

```sh
flutter analyze
flutter test
flutter test -d <device-id> integration_test/registration_test.dart
flutter build apk --release
flutter build ios --simulator
```

Static analysis reported no issues, and all 41 unit and widget tests passed. The suite covers bundled offline images, catalog upgrades, pull-to-refresh, and reconnection. The airplane-mode integration test passed on a fresh Android emulator install. The Android release build passed from a clean source export, and the Android APK and extracted iOS Simulator app were each installed and launched.

`JDonuts-Demo.mp4` shows registration, logout, login, Home, Product Detail, and Rewards on Android. The second chapter begins around 1:31 and repeats the flow from a fresh install with airplane mode enabled and Wi-Fi off.

### Airplane-mode check

Use a fresh install on a dedicated emulator, enable airplane mode, and turn Wi-Fi off. Run `flutter test -d <device-id> integration_test/offline_store_test.dart`. The test supplies a local demo account, uses the platform connectivity service, and checks bundled artwork and the offline banner on Home, Product Detail, and Rewards, including shop artwork on Home.

## Animations

Onboarding and Welcome animate their content on entry. Registration screens slide and fade, the progress ring changes to a check, and incorrect OTP input shakes. Home sections enter in order, the banner carousel advances automatically, and the feed scrolls past the hero at a different rate. Product images use Hero transitions, quantity changes animate, and the bottom navigation pill slides between selected destinations.

Rewards animates the points count and ring, staggers challenge cards, and pulses completed challenges. Donut and coffee artwork show challenge progress. Reduce Motion skips route and image transitions, pauses the carousel, replaces animated loading feedback with static indicators, and shows Rewards at its final points value.

## Known gaps

- Four products without source photos, the shared storefront, and the demo avatar use generated sample artwork. Product codes and some prices remain prototype data.
- Layout and artwork are approximations of the client mock-ups. The Rewards tier ladder and tab indicator are static, and profile-mode frame rate has not been measured.
- The OTP control displays six boxes backed by one text field. It supports numeric entry, backspace, paste, autofill, clearing and error shake, but does not use six independently focusable fields.
- Social, legal, Menu and Wallet actions show placeholder sheets; they are not integrations.
- Burmese localization has not been professionally reviewed; some platform control labels use an English fallback.
- The reachability check uses Google's 204 endpoint, which may be unavailable in some networks. The prototype refreshes from the bundled catalog.
- Session restoration failures need more complete user-facing handling.
- Small-screen Home and Rewards widget tests cover 1.3 text scaling. Broader accessibility and screen-size coverage, and the integration flow on iOS, still need verification on target devices.

## Time spent

Not tracked.
