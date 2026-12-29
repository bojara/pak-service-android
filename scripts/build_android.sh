#!/usr/bin/env bash
set -euo pipefail
if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK پیدا نشد. ابتدا Flutter را نصب و به PATH اضافه کنید." >&2
  exit 1
fi
if [ ! -d android ]; then
  flutter create --platforms=android --org ir.pakservice --project-name pak_service .
fi
flutter pub get
flutter analyze
flutter test
flutter build apk --release
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
