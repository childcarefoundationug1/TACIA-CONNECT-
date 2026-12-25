# TACIA CONNECT sandbox review

## Work completed

This review and source update was performed against the uploaded `TACIA_CONNECT_COMPLETE_SOURCE_REVISED.zip` archive. The original, unmodified TACIA organisational logo is used inside the app. The glossy circular logo is launcher-only. The supplied MP4 is the sole launch animation; the previous GIF was removed from the active project.

### Application source
- Made authentication profile preparation stateful and cached per UID so the profile-creation future is not restarted on every widget rebuild.
- Changed member profile creation to a Firestore transaction and handled the registration/auth-state race where an initially blank display name could otherwise be retained.
- Improved authentication validation, user-facing error messages, password reset feedback and mounted-state checks.
- Reworked profile hydration to load both the private user document and talent document, and added validation consistent with the Firestore field limits.
- Made profile photo upload errors visible and kept upload and profile-save states separate.
- Made talent discovery resilient to malformed Firestore category and name fields.
- Added safe community publishing, character limits, owner deletion and clearer error handling.
- Added duplicate-safe event registration and member cancellation.
- Added opportunity applications, duplicate protection, member withdrawal and administrator status review.
- Added an About TACIA page based on the organisation's supplied mission, vision, purpose, values and activities.
- Added a custom-claim-gated admin entry point and console for publishing events/opportunities, reviewing opportunity applications and moderating community updates.

### Firebase security and CI
- Tightened Firestore user and talent document field allowlists and validation.
- Added parent-document publication checks for event registrations and opportunity applications.
- Restricted application records to the member owner and trusted administrators; members can withdraw their own records.
- Restricted community moderation updates to administrators and preserved owner deletion.
- Added explicit Storage delete ownership and MIME/size constraints, plus a default-deny fallback. Profile images are referenced by Storage path and fetched through the authenticated Firebase SDK rather than storing long-lived download-token URLs.
- Updated Android CI to validate the Firebase project/package identity, configure Google Services for Kotlin or Groovy Gradle files, set Android minSdk 23, run analysis/tests, build the APK and upload build metadata.
- Pinned direct Dart/Flutter package versions and removed dependencies not used by the current application source.

## Checks performed in this sandbox

- ZIP integrity check passed.
- YAML parsing passed for `pubspec.yaml` and the GitHub Actions workflow.
- JSON parsing passed for `firebase.json` and Firestore indexes.
- Firebase config path references were checked.
- Both embedded Python scripts in the workflow passed Python syntax compilation.
- The Gradle configuration script passed synthetic Kotlin DSL and Groovy fixtures.
- Dart source delimiter and relative-import scans passed.
- Whitespace hygiene scan passed.
- The supplied logo GIF was verified byte-for-byte unchanged (716,027 bytes).

## Checks not performed

- Flutter and Dart SDKs are not installed in this sandbox, so `flutter pub get`, `dart format`, `flutter analyze`, `flutter test` and the Android build were not run.
- No Firebase Emulator Suite was available, so Firestore and Storage rules were not emulator-tested.
- No live Firebase rules were deployed.
- No GitHub Actions workflow was dispatched.
- No APK was built or installed on a physical Android device.

## Production gaps that remain

- Verify Firebase Authentication, Firestore and Storage configuration end-to-end.
- Run security-rule tests in the Firebase Emulator Suite before deployment.
- Provision administrator claims through a trusted Admin SDK and test admin access.
- Add trusted FCM token registration and server-side notification delivery if required.
- Build private messaging only with membership checks, blocking, reporting, moderation and retention.
- Add event capacity, organiser tools and attendance; add full opportunity lifecycle workflows.
- Complete safeguarding, age/guardian consent, privacy, terms, account deletion, data export and retention operations.
- Perform real-device, security and organisational acceptance testing.

No commit, push, Firebase deployment, public release or APK build was performed as part of this sandbox work.
