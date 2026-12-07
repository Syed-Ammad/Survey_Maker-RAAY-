#!/usr/bin/env bash
set -euo pipefail

BACKEND="${1:-mock}"

echo "==> Installing dependencies & generating localizations..."
flutter pub get
flutter gen-l10n

echo "==> Running static analysis & tests..."
flutter analyze
flutter test

echo "==> Building hardened release APK (BACKEND=${BACKEND})..."
flutter build apk --release \
  --dart-define="BACKEND=${BACKEND}" \
  --obfuscate \
  --split-debug-info=build/symbols

echo "==> APK ready: build/app/outputs/flutter-apk/app-release.apk"
