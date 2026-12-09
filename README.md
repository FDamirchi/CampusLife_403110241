# CampusLife — Student 403110241

Offline Flutter application for the Sharif Mobile Programming HW2 assignment.

> **Verification status:** This repository is a comprehensive **source implementation**, not a verified pixel-perfect port of Figcraft. The original `.figcraft` file, Product Overview PDF, and database schema could not be retrieved in this environment; Flutter and Android SDKs were not installed. Source structure and file integrity were inspected, but **compilation, widget tests and APK build must be run in Flutter or GitHub Actions** before submission. Do not submit it as fully tested without a successful build and manual review.

## Source files & functionality

| Screen | What works in the source |
| --- | --- |
| Home | Summary statistics, today's classes, upcoming tasks, completion toggles, upcoming events, quick actions |
| Timetable | Daily schedule and full-week timeline, navigating to lesson details, add lessons |
| Courses | Active semester course cards, search, add course, navigate to details |
| Course details | Instructor, room, all meeting slots; create/update/delete/complete assignments, projects, exams and quizzes; filter by type; edit/delete course |
| Calendar | Day selection, navigate months, markers for deadlines/events, event editing and task navigation |
| Events | University/personal filters, create/edit/delete, time/date/location/notes |
| Profile | Edit identity, display academic information, store preferences, import/export JSON backups, reset mock data |

### Domain and code layout

- `lib/models/entities.dart`: strongly typed course, time slot, academic task, and campus event models with JSON serialization.
- `lib/data/app_store.dart`: `ChangeNotifier` state, CRUD, local persistence, relational cascading delete, backup import/export validation, timetable collision detection.
- `lib/core/app_theme.dart`: centralized color and typography values. **Placeholder values** pending design inspection.
- `lib/widgets/editors.dart`: modal forms, validation, multi-session class editing and collision warnings.
- `lib/widgets/common.dart`: shared cards, headings, confirmation dialogs and empty states.
- `lib/pages/`: UI pages, course detail and adaptive app shell.
- `test/`: store unit tests and UI smoke tests.
- `.github/workflows/flutter-ci.yml`: CI job that runs analysis/tests and builds a release APK artifact.
- `tool/build_apk.sh` and `tool/build_apk.ps1`: local setup, verification and APK build scripts.

### Local persistence

On first launch, the app initializes demo courses, activities and events. After edits, it stores a JSON snapshot in `shared_preferences`, locally on the device, with an ordered write queue. There is no backend, account login or cloud synchronization. A JSON backup can be copied to the clipboard and imported from the profile page. This **does not implement a SQLite/Drift database**; the assignment explicitly permits local and mock data but exact alignment with `DATABASE_SCHEMA.md` cannot be confirmed until that file is available.

## Build instructions

Needs: Flutter 3.29.3+ compatible, Android SDK, JDK 17, internet on first dependency download.

**Linux/macOS**:

```bash
cd CampusLife_403110241
bash tool/build_apk.sh
```

**Windows PowerShell**:

```powershell
cd CampusLife_403110241
powershell -ExecutionPolicy Bypass -File tool/build_apk.ps1
```

Both scripts run:

1. `flutter create --platforms=android --project-name campuslife_403110241 --org ir.sharif.mp .` **only if the Flutter Gradle wrapper is missing**. The Flutter SDK supplies the wrapper and generated Android platform files; the binary wrapper cannot be distributed from this environment.
2. `flutter pub get`
3. `flutter analyze`
4. `flutter test`
5. `flutter build apk --release`

If all succeed, the artifact is: `build/app/outputs/flutter-apk/app-release.apk`.

To run without building the release APK:

```bash
flutter run
```

### GitHub Actions

Push this project to **your own repository**, open **Actions** and run `CampusLife Android build` (or trigger by pushing). If the CI job succeeds, download the `CampusLife-403110241-APK` artifact. CI is provided but **has not been executed here**.

## Mandatory package naming inconsistency

Assignment states `ir.sharif.mp.403110241`, but Android application IDs must have segments starting with a letter. So the valid and buildable identifier used here is **`ir.sharif.mp.s403110241`** (Kotlin namespace and Gradle application ID). Android app display name **is exactly `403110241`**. Ask the teaching assistant for a waiver/explanation; the source does **not** meet the literal invalid package requirement.

Reference: https://developer.android.com/build/configure-app-module

## Important verification checklist before submission

- [ ] Open the official `CampusLife_inspect.figcraft` and match each screen's sizes, colors, fonts, spacing, icons and assets. **Not done.**
- [ ] Compare behavior with `Campuslife Product Overview.pdf` and adjust any differing flows. **Not done.**
- [ ] Check database expectations against `DATABASE_SCHEMA.md`. **Not done.**
- [ ] Add the approved `CampusLife_Logo.png` if its use is permitted. **Not done.**
- [ ] Run `flutter analyze` and correct all reported errors/warnings. **Not run.**
- [ ] Run `flutter test` and correct failures. **Not run.**
- [ ] Run `flutter build apk --release` and test installing/opening the APK. **Not run.**
- [ ] Test on 320dp and 400dp Android phones and at least one tablet; verify RTL and no overflowing widgets. **Not run.**
- [ ] Test persistence by restarting app, activity completion, course meeting edits, calendar events, backups and corrupted import rejection. **Not manually run.**
- [ ] Confirm package ID workaround with the course staff.

Current app uses **Gregorian** calendar dates (despite Persian RTL labels); it has not been confirmed whether the approved design requires a Jalali calendar. Notifications toggle records a preference only; it **does not schedule Android notifications**. Release APK is configured with the Flutter template's debug signing key, which is sufficient for local educational installation but not for Play Store release.

## Presentation

See `PRESENTATION_FA.md` and `CampusLife_Presentation_403110241.pptx`. Demo scenarios and disclosure of unfinished validation are included. Before the final course presentation, replace the test status and add actual emulator screenshots after a successful build.

Official assignment: https://github.com/sahrif-mp-ir/14051-HW2
