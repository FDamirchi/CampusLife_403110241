#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v flutter >/dev/null 2>&1; then
  echo 'Flutter SDK is missing. Install Flutter 3.29+ and add flutter to PATH.' >&2
  exit 1
fi

# The distribution archive intentionally excludes Flutter's proprietary/generated
# Gradle wrapper binary. Generate missing Android platform files locally.
if [[ ! -f android/gradle/wrapper/gradle-wrapper.jar || ! -f android/gradlew ]]; then
  echo 'Generating standard Flutter Android bootstrap files...'
  flutter create --platforms=android --project-name campuslife_403110241 --org ir.sharif.mp .
fi

# Verify Flutter's scaffolding did not replace the homework identifiers.
if ! grep -q 'applicationId = "ir.sharif.mp.s403110241"' android/app/build.gradle.kts; then
  echo 'ERROR: Android applicationId was changed. Restore ir.sharif.mp.s403110241 in android/app/build.gradle.kts.' >&2
  exit 2
fi
if ! grep -q 'android:label="403110241"' android/app/src/main/AndroidManifest.xml; then
  echo 'ERROR: Android display name was changed. Restore label 403110241.' >&2
  exit 2
fi

flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release

echo 'APK: build/app/outputs/flutter-apk/app-release.apk'
