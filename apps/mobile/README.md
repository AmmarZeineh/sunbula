# Sunbula mobile

The Flutter app. The Flutter version is pinned in [`tool/flutter_version`](tool/flutter_version),
which CI reads too.

## Checks

```sh
dart run build_runner build --delete-conflicting-outputs
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --exclude-tags golden
./tool/check_goldens.sh   # needs Docker
```

CI runs plain `flutter test`, goldens included, on Linux.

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
