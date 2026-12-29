#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_HOME:?Set ANDROID_HOME}" "${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME}"
(cd web && npm ci && bash bundle.sh)
cp web/assets/* android/app/src/main/assets/
bash native.sh
flutter analyze
flutter test
flutter build apk --release
