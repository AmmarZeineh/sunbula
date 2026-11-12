# Sunbula mobile

The Flutter app for mosque managers, teachers and parents (Android and iOS). The Flutter version
is pinned in [`tool/flutter_version`](tool/flutter_version), which CI reads too.

## Setup

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # drift, freezed
```

`pub get` also generates the localizations (`lib/l10n/app_localizations*.dart`) from
`lib/l10n/app_ar.arb`. The app ships in Arabic only.

Once packages are fetched, pass `--no-pub` to `flutter test`, `flutter analyze` and `flutter build`.
Without it every command runs `pub get` again, which over a slow connection takes many minutes.

### Mushaf fonts (prerequisite)

The glyph-exact renderer draws each page with its QPC V1 page font (King Fahd Complex, 1405H
print) from `assets/mushaf/fonts/`. The fonts are in the repository for test builds only: **their
licence is not recorded yet, so no build with them may be released** until it is.

Without them, run with `--dart-define=MUSHAF_RENDERER=fallback`. That renderer draws the same
lines in KFGQPC Uthmanic HAFS.

The page data (`assets/mushaf/mushaf-pages-v1.json`) comes from `packages/quran-data`.
`tool/sync_mushaf.sh` copies it with its sha256, and a test checks the copy.

## Running

```sh
docker compose --profile app up -d          # at the repo root: Postgres, migrations, API
flutter run --no-pub -d <device>
```

| `--dart-define`   | Meaning                                                                  |
| ----------------- | ------------------------------------------------------------------------ |
| `API_BASE_URL`    | The API origin, no path (`https://api.example.com`). Required in release. |
| `MUSHAF_RENDERER` | `glyphExact` (default) or `fallback`.                                    |

Debug and profile builds default to the local API: `http://localhost:3000` on the iOS simulator,
`http://10.0.2.2:3000` on an Android emulator. On a physical phone, pass the computer's LAN
address.

Push notifications use Firebase project `sunbula-63`; its configuration files are committed
(`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`).
If Firebase cannot start, the app runs without notifications.

## The API client

`packages/sunbula_api` is generated from `apps/api/openapi.json` and committed:

```sh
pnpm --filter api openapi    # at the repo root, after an API change
./tool/generate_api.sh       # Node 22+, Java 11+
```

CI regenerates it and fails when the committed package differs.

## Checks

```sh
dart format --set-exit-if-changed lib test integration_test
flutter analyze --no-pub --fatal-infos
flutter test --no-pub --exclude-tags golden
./tool/check_goldens.sh      # needs Docker
flutter build ios --no-codesign --simulator --no-pub
```

CI runs the same format and analyze checks, plain `flutter test` with the goldens on Linux, and
`flutter build apk --debug`. `test/architecture_test.dart` enforces the layering: domain code
imports no Flutter or data code, presentation imports no data code, and features use the design
tokens instead of raw colours and text styles.

## Goldens

The golden tests (tag `golden`) compare widgets against the PNGs in `test/goldens`. Those PNGs are
recorded on Linux, because CI runs there and macOS rasterizes glyphs differently, so the goldens
fail on a Mac by a few pixels.

- `./tool/check_goldens.sh` runs the golden tests in a Linux Docker container. On a failure the
  diff images are in `build/golden_failures`.
- `./tool/update_goldens.sh` re-records `test/goldens` the same way. Look at the changed PNGs before
  committing them.

Never record goldens with `flutter test --update-goldens` on macOS. Both scripts work on a copy of
the app inside the container, so nothing but the PNGs is written back to the checkout. The container
runs Docker's native architecture; `GOLDENS_PLATFORM=linux/amd64` runs it emulated, like the x86_64
CI runners. The first run downloads the Flutter SDK into the Docker volume
`sunbula-flutter-sdk-<version>-<arch>` (pub packages go to `sunbula-pub-cache`); later runs reuse
them, and an interrupted download resumes on the next run.

## End-to-end journey

`integration_test/offline_class_test.dart` runs the real app on a simulator or emulator against
the local API over real HTTP:

1. A manager who also teaches signs in, and the chooser appears.
2. With the network switched off, they take attendance (one student absent) and record 78:1–40
   with one forgotten word.
3. Four records wait on the phone (three attendance marks and the recitation), and sign-out is
   refused.
4. Back online, the queue drains.
5. The guardian signs in and sees the recitation with its mistake.

```sh
flutter devices                      # pick a booted simulator or emulator
./tool/run_journey.sh <device-id>
```

The script starts the stack and creates the journey's admin (`JOURNEY_ADMIN_PHONE`,
`JOURNEY_ADMIN_PASSWORD`; local defaults in the script). It runs the test, then checks in Postgres
that the server queued exactly one `RECITATION_RECORDED` and one `ABSENCE_RECORDED` for the
journey's circle. Each run seeds new accounts.

The journey needs a device and the Docker stack, so CI does not run it; run it before a release
and after changes to sync, sign-in or the class screen.

## Release

- Android: [`docs/android-release.md`](docs/android-release.md).
- iOS: [`docs/ios-release.md`](docs/ios-release.md).
