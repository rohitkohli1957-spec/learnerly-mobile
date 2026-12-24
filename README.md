# Learnerly Mobile

Flutter learning app prototype with course discovery, course details, embedded YouTube lessons and local learning progress.

## Run locally

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

## Current prototype

- Guest-first experience: no sign-in or user verification required.
- Home, Explore, My Learning and Profile tabs.
- Sample course catalogue and course details.
- Embedded YouTube playback through the official YouTube IFrame Player API.
- Lesson completion stored locally in SQLite using sqflite.
- Attribution for the Big Buck Bunny sample appears in the course details.

Big Buck Bunny is by the Blender Foundation and is licensed under CC BY 3.0. Other sample video IDs are player demonstrations/placeholders, not verified educational content; replace them with verified videos whose owners permit embedding before public release.

YouTube controls, availability, advertising and embedding restrictions remain controlled by YouTube and each video owner. Basic embedded playback does not require a YouTube API key or Learnerly account verification.

## Android builds

```bash
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

GitHub Actions uploads architecture-specific APKs and an AAB as artifacts. These builds are for testing. Play Store distribution requires production signing and release configuration.

## Not yet connected

Authentication, remote APIs, cross-device synchronization, real course content management, quizzes and production analytics.
