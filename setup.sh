#!/usr/bin/env bash
set -euo pipefail
command -v flutter >/dev/null || { echo "Flutter SDK not found on PATH"; exit 1; }

if [ ! -d android ]; then
  flutter create --org com.jdonuts --project-name jdonuts_app \
    --platforms=android,ios _scaffold
  cp -r _scaffold/android _scaffold/ios _scaffold/.metadata .
  rm -rf _scaffold
fi

flutter pub add flutter_riverpod go_router drift drift_flutter path_provider \
  flutter_secure_storage cached_network_image connectivity_plus intl shimmer
flutter pub add dev:drift_dev dev:build_runner dev:mocktail dev:very_good_analysis
flutter pub get
flutter gen-l10n
flutter analyze || true
flutter test
flutter --version
