$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw 'Flutter 3.29+ is not installed or is not on PATH.'
}
if (-not (Test-Path 'android/gradle/wrapper/gradle-wrapper.jar') -or -not (Test-Path 'android/gradlew')) {
  flutter create --platforms=android --project-name campuslife_403110241 --org ir.sharif.mp .
  if ($LASTEXITCODE -ne 0) { throw 'Flutter bootstrap failed' }
}
if (-not (Select-String -Path 'android/app/build.gradle.kts' -Pattern 'applicationId = "ir.sharif.mp.s403110241"' -Quiet)) {
  throw 'Incorrect Android applicationId. Restore ir.sharif.mp.s403110241.'
}
if (-not (Select-String -Path 'android/app/src/main/AndroidManifest.xml' -Pattern 'android:label="403110241"' -Quiet)) {
  throw 'Incorrect display name: 403110241 is required.'
}
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
flutter analyze --no-fatal-infos
if ($LASTEXITCODE -ne 0) { throw 'flutter analyze failed' }
flutter test
if ($LASTEXITCODE -ne 0) { throw 'flutter test failed' }
flutter build apk --release
if ($LASTEXITCODE -ne 0) { throw 'flutter build apk failed' }
Write-Output 'APK: build/app/outputs/flutter-apk/app-release.apk'
