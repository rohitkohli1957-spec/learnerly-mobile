# Learnerly Mobile

Flutter starter application with automated quality checks and Android APK builds.

## Prerequisites

- Flutter stable SDK
- Dart SDK bundled with Flutter
- Android SDK (for local APK builds)

## Run locally

```bash
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter run
```

## Build an APK locally

```bash
flutter build apk --release
```

The APK is generated at:

`build/app/outputs/flutter-apk/app-release.apk`

## CI/CD

GitHub Actions runs on pushes to `main` and pull requests targeting `main`. It generates the Android platform scaffold in CI, checks formatting, runs static analysis and tests, builds a release APK, and uploads it as the `learnerly-android-apk` workflow artifact.

Open **Actions → Flutter CI → latest successful run → Artifacts** to download the APK.

The initial release build uses Flutter's default debug-key signing behavior when no production keystore is configured. It is suitable for testing/sideloading, not Play Store publication. Configure secure Android signing secrets before distributing a production release.

## Project structure

- `lib/main.dart` — app entry point and starter screen
- `test/widget_test.dart` — widget-level smoke test
- `test/counter_test.dart` — unit test for the sample counter state
- `.github/workflows/flutter-ci.yml` — CI and APK artifact pipeline
