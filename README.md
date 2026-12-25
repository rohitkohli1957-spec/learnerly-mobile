# Learnerly Mobile

Flutter learning app prototype with API-backed course discovery, course details, embedded YouTube lessons and local learning progress.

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
- Course and lesson data loaded from `GET /api/v1/courses`.
- The course catalogue is cached in SQLite and refreshed from the API at app startup; cached data is used while the API is unreachable.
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

Authentication, remote profile and progress APIs, cross-device synchronization, quizzes and production analytics. Profile editing and lesson completion currently remain local prototype behavior.

## Run with the API

Start the FastAPI backend from `ElearningBackend` with `uvicorn app.main:app --reload --host 0.0.0.0 --port 8000`.
The Android emulator uses `http://10.0.2.2:8000` by default. Override the URL for another device or host with `--dart-define=API_BASE_URL=http://<host>:8000`.
