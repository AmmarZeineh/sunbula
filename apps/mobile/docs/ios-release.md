# iOS release

The steps from an Apple Developer account to the App Store. The app's bundle id is
`com.sunbula.app`, its display name is سنبلة, and Firebase project `sunbula-63` already holds the
iOS app (`ios/Runner/GoogleService-Info.plist`).

## Blockers

- **Mushaf font licence.** The QPC V1 page fonts in `assets/mushaf/fonts/` have no recorded
  licence. Either record it, or remove the fonts and ship the fallback renderer
  (`--dart-define=MUSHAF_RENDERER=fallback`). Do this before any upload, TestFlight included.
- **Apple Developer Program membership** (organisation or individual). An organisation account
  needs a D-U-N-S number and takes longer to approve.

## 1. Account and identifiers

1. In [Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources),
   register the App ID `com.sunbula.app` with the **Push Notifications** capability.
2. In App Store Connect, create the app: name سنبلة, primary language Arabic, bundle id
   `com.sunbula.app`, and an SKU such as `sunbula-ios`.

## 2. Signing

The project uses automatic signing (`CODE_SIGN_STYLE = Automatic`). In Xcode, open
`ios/Runner.xcworkspace`, select the Runner target, then **Signing & Capabilities**:

1. Choose the team. Xcode writes `DEVELOPMENT_TEAM` into the project; commit that change.
2. Add the **Push Notifications** capability. Xcode creates `Runner/Runner.entitlements` with
   `aps-environment`; commit it.
3. Add **Background Modes → Remote notifications**, so a notification reaches the app in the
   background (this adds `UIBackgroundModes` to `Info.plist`).

Neither capability is in the project yet. Without them the app builds and runs, but iOS never
delivers a push.

## 3. APNs key → Firebase

1. In Certificates, Identifiers & Profiles → **Keys**, create a key with **Apple Push
   Notifications service (APNs)** enabled. Download the `.p8` file (it can be downloaded only once)
   and note its Key ID and your Team ID.
2. In the Firebase console → project `sunbula-63` → Project settings → **Cloud Messaging** → the
   iOS app, upload the `.p8` with the Key ID and Team ID as the APNs authentication key.
3. Keep the `.p8` in the team's password manager. It never goes into the repository.

The API sends through Firebase. For notifications to be sent, the production API must have
`FIREBASE_SERVICE_ACCOUNT_JSON` set; while it is empty, pushes are only logged.

## 4. Build

Set the version in `pubspec.yaml` (`version: 1.0.0+1`): the part before `+` is the App Store
version, and the number after it is the build number. Every upload needs a higher build number.

```sh
flutter build ipa --release \
  --dart-define=API_BASE_URL=https://<production API origin>
```

Build without `--no-pub` here: only a build that resolves packages regenerates the plugin
registrants for release, leaving out dev-only plugins such as `integration_test`. With `--no-pub`
the registrant left by `pub get` is used, and it includes them. Afterwards, `flutter pub get
--offline` restores the debug registrant for local `--no-pub` runs.

A release build refuses to start without `API_BASE_URL`. The archive lands in
`build/ios/archive/` and the `.ipa` in `build/ios/ipa/`.

Before uploading, run the whole gate and the end-to-end journey (`README.md`).

## 5. Export compliance

The app uses only HTTPS through the system's networking, which is exempt encryption. Add this to
`ios/Runner/Info.plist` so App Store Connect stops asking on every build:

```xml
<key>ITSAppUsesNonExemptEncryption</key>
<false/>
```

## 6. Upload and TestFlight

1. Upload the `.ipa` with Apple's **Transporter** app, or open the archive in Xcode → Organizer →
   Distribute App → App Store Connect.
2. Once the build is processed, add **internal testers** (people on the App Store Connect team,
   up to 100) in TestFlight. They can install it straight away.
3. **External testers** (teachers and parents from a pilot mosque) need a TestFlight group and one
   Beta App Review of the build. Give the reviewer a demo account (see the listing below).

## 7. App Store listing

| Item | Notes |
| --- | --- |
| Name, subtitle, description, keywords | In Arabic. The owner writes or approves them. |
| Category | Education. |
| Screenshots | 6.9" iPhone (1320 × 2868). The app is iPhone-only (`TARGETED_DEVICE_FAMILY = 1`, owner, 2026-11-12), so no iPad set is needed; iPads run it as an iPhone app. |
| Privacy policy URL | Required. The app stores phone numbers and names, and children's recitation records. |
| App Privacy | Declare contact info (phone number, name) and user content (recitation records), linked to the user and not used for tracking. |
| Age rating | Questionnaire in App Store Connect; the app has no user-generated public content. |
| Sign-in for review | Accounts exist only by invitation, so the reviewer needs a demo teacher account and a demo guardian account, with their passwords in **App Review Information**. Seed them on production in a demo mosque. |
| Support URL | Required. |

## 8. Submit

Choose the build, answer the review questions, and submit. Choose a manual release, so the
version goes live only when the API it talks to is ready.
