# Android release

The steps from a Google Play developer account to the Play Store. The app's application id is
`com.sunbula.app`, its label is سنبلة, and Firebase project `sunbula-63` already holds the Android
app (`android/app/google-services.json`).

## Blockers

- **Mushaf font licence.** The QPC V1 page fonts in `assets/mushaf/fonts/` have no recorded
  licence. Either record it, or remove the fonts and ship the fallback renderer
  (`--dart-define=MUSHAF_RENDERER=fallback`). Do this before any upload, internal testing included.
- **Google Play developer account.** A one-time registration fee and identity verification. A new
  *personal* account must run a closed test with at least 12 testers for 14 days in a row before
  it can apply for production; an *organisation* account (needs a D-U-N-S number) does not.

## 1. Upload key

Google Play App Signing keeps the key that signs what users install. You sign each upload with
your own **upload key**, which Google can reset if it is lost.

1. Create the key once, outside the repository:

   ```sh
   keytool -genkeypair -v -keystore ~/sunbula-upload.jks -storetype JKS \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties` (ignored by git, as are `*.jks` and `*.keystore`):

   ```properties
   storePassword=<store password>
   keyPassword=<key password>
   keyAlias=upload
   storeFile=/Users/<you>/sunbula-upload.jks
   ```

   `storeFile` is absolute, or relative to `android/`.

3. Keep the `.jks` file and both passwords in the team's password manager. They never go into the
   repository.

`android/app/build.gradle.kts` signs release builds with this key when `key.properties` exists.
Without it, release builds are signed with the debug key: `flutter run --release` still works, but
Google Play refuses the upload.

## 2. Build

Set the version in `pubspec.yaml` (`version: 1.0.0+1`): the part before `+` is the version name
users see, and the number after it is the version code. Every upload needs a higher version code.

```sh
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://<production API origin>
```

Build without `--no-pub` here: only a build that resolves packages regenerates the plugin
registrants for release, leaving out dev-only plugins such as `integration_test`. With `--no-pub`
the registrant left by `pub get` is used, and it includes them. Afterwards, `flutter pub get
--offline` restores the debug registrant for local `--no-pub` runs.

A release build refuses to start without `API_BASE_URL`. The bundle lands in
`build/app/outputs/bundle/release/app-release.aab` (about 121 MB, mostly the mushaf page fonts;
Play delivers each phone only what it needs). To check it was signed with the upload key:

```sh
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

Before uploading, run the whole gate and the end-to-end journey (`README.md`).

## 3. Play Console: the app

1. **Create app**: name سنبلة, default language Arabic, app (not game), free.
2. **App signing**: on the first upload, accept Google Play App Signing (the default).
3. **Push notifications** need nothing on the Play side. Firebase Cloud Messaging works with
   `google-services.json`. For notifications to be sent, the production API must have
   `FIREBASE_SERVICE_ACCOUNT_JSON` set; while it is empty, pushes are only logged. On Android 13
   and later the app asks for the notification permission itself.

## 4. Testing tracks

1. **Internal testing**: up to 100 testers by email list. Builds are available within minutes,
   with no review. Use it for the team's own phones.
2. **Closed testing**: teachers and parents from a pilot mosque, by email list or Google Group.
   This is the track a new personal account must run with 12 or more testers for 14 days before
   production.
3. **Production**: once the API it talks to is ready. Use a staged rollout (for example 20%) for
   the first release, and turn on managed publishing so an approved build goes live only when you
   press publish.

## 5. Store listing and policy forms

| Item | Notes |
| --- | --- |
| Short and full description | In Arabic. The owner writes or approves them. |
| App icon | 512 × 512 PNG. |
| Feature graphic | 1024 × 500. |
| Screenshots | Phone screenshots, at least 2. The app is phone-first, so no tablet set is needed. |
| Category | Education. |
| Privacy policy URL | Required. The app stores phone numbers and names, and children's recitation records. |
| Data safety | Declare personal info (name, phone number) and app activity (recitation and attendance records): collected, encrypted in transit, not shared with third parties, not used for ads. Say how a user asks for deletion. |
| Target audience and content | The users are teachers, mosque managers and parents (18 and over). Children do not use the app, but it holds records about them: say so where the form asks. If the audience were to include children, Google's Families policy would apply. |
| Content rating | IARC questionnaire in the Play Console; the app has no user-generated public content. |
| App access | Accounts exist only by invitation, so the reviewer needs a demo teacher account and a demo guardian account, with their passwords. Seed them on production in a demo mosque. |
| Ads | None. |

## 6. Submit

Upload the `.aab` to a track, add release notes in Arabic, and send it for review. The first review
of a new app can take several days; later updates are usually faster.
