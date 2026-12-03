# J'Donuts

A Flutter customer-app prototype with a fake phone authentication flow and a locally seeded catalog.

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

Riverpod provides dependencies and database streams, allowing repositories and connectivity to be replaced in tests. go_router refreshes its guard when the session changes. Authentication users and sessions are stored in secure storage. The catalog is read from Drift; the seed files are inserted in a transaction on first use. A versioned catalog update adds the new sample products while preserving existing member and cart data. A mock refresh reapplies catalog seed data on pull-to-refresh and connectivity recovery while preserving the member record. The connectivity check combines network interface status with an HTTP reachability check.

Home and Rewards use the same member record from `member.json`, resolving the differing member values in the supplied mock-ups.

## Verification

```sh
flutter analyze
flutter test
flutter test integration_test
flutter build apk --release
flutter build ios --simulator
```

The integration test exercises registration, Home, and product detail. It passed on a connected Android 16 device.

## Animations

Onboarding uses the supplied logo with staggered entrances; welcome tiles and title enter in sequence. Registration screens slide and fade, the progress ring changes to a check, and incorrect OTP input shakes. Buttons scale on press and cross-fade into loading. Home sections enter in order, the banner carousel advances automatically, product images use Hero transitions, and quantity changes animate. The bottom navigation pill slides between selected destinations.

Rewards uses one controller for the points count and ring, tier ladder, badge, staggered challenge cards and completed-challenge pulse. Challenge progress is painted in segments for donuts and as an arc for coffee. Reduced motion disables or shortens these animations.

## Known gaps

- Selected product images are bundled from the [J’Donuts menu](https://jdonuts.com/en/menu), with their source URLs retained in seed data. The storefront photo is a generic online sample, not a verified photo of each listed branch. Some older products and the member avatar still use fallback artwork. Product codes and some prices remain prototype data.
- Layout and artwork are approximations of the client mock-ups, and a profile-mode 60 fps measurement has not been performed.
- The OTP control displays six boxes backed by one text field. It supports numeric entry, backspace, paste, autofill, clearing and error shake, but does not use six independently focusable fields.
- Social, legal, Menu and Wallet actions show placeholder sheets; they are not integrations.
- Burmese localization has not been professionally reviewed; a few legal/provider strings remain in English.
- The reachability check uses Google's 204 endpoint, which may be unavailable in some networks. Refresh is a local mock, not a server sync.
- Session restoration and refresh failures need more complete user-facing handling.
- Small-screen Home and Rewards widget tests cover 1.3 text scaling. Broader accessibility and screen-size coverage, and the integration flow on iOS, still need verification on target devices.

## Time spent

Not tracked.
