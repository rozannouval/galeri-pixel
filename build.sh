#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_HOME:?Set ANDROID_HOME}" "${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME}"
npm ci
npm test
(cd web && npm ci && bash bundle.sh)
cp web/assets/* app/src/main/assets/
bash mobile.sh
bash native.sh
gradle :app:assembleRelease
