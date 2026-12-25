# TACIA CONNECT

**TALENTS CALLING IN AFRICA**
**The African Wave for Talent Expo**

TACIA CONNECT is a Flutter and Firebase Android application for TACIA INITIATIVES LIMITED. It supports the organisation's mission of identifying, nurturing, promoting and developing talent among young people across Africa and beyond.

## Included application capabilities

- Original, unmodified TACIA organisational logo used inside the app for sign-in and fallback branding.
- Firebase email/password registration, sign-in and password reset.
- Private member profile creation and editing.
- Member talent profiles with categories, headline, location, biography and profile photograph.
- Searchable talent discovery for signed-in members.
- Organisation-published events and member registration records.
- Organisation-published opportunities with member applications and withdrawal.
- Community publishing, live feed and owner deletion.
- TACIA About page containing the organisation's vision, mission, purpose, values and activities.
- Claim-gated administration console for publishing events and opportunities, reviewing opportunity applications and moderating community updates.
- Firestore and Storage rules with owner checks, admin custom-claim checks, field allowlists and upload limits.
- GitHub Actions workflow for analysis, tests and Android release APK artifact creation.

## Important production boundary

The source is an application foundation, not a fully launched production service. The mobile app does not provision administrator claims, run a trusted notification server, provide private one-to-one messaging, or replace TACIA's safeguarding and moderation operations. Those require trusted backend services, documented policies and end-to-end testing.

The administration console is visible only when the signed-in Firebase ID token contains `admin: true`. Assign this claim only through a trusted Admin SDK environment. Never let a mobile client assign its own role or claim.

## Firebase project and Android identity

- Firebase project: `tacia-connect`
- Android application ID: `com.tacia.connect`
- Firebase Storage bucket: `tacia-connect.firebasestorage.app`

In Firebase Console:

1. Enable Email/Password under Authentication > Sign-in method.
2. Create a Cloud Firestore database.
3. Create/enable the project's Firebase Storage bucket.
4. Confirm the Android app package is exactly `com.tacia.connect`.
5. Download the matching `google-services.json`.
6. Configure the GitHub Actions secret described below.
7. Review and deploy the supplied Firestore rules, indexes and Storage rules from a trusted development environment. The intended explicit deployment command is `firebase deploy --only firestore:rules,firestore:indexes,storage --project tacia-connect`. Do not run it until the rules have been tested and deployment is authorised.
8. Provision administrator custom claims only through the Admin SDK.

Do not commit `google-services.json` or any service-account private key.

## GitHub Actions Firebase secret

Add a repository Actions secret named `TACIA_GOOGLE_SERVICES_JSON_BASE64`.

From Termux, with the correct TACIA `google-services.json` in Downloads:

```bash
base64 -w 0 /sdcard/Download/google-services.json \
  | gh secret set TACIA_GOOGLE_SERVICES_JSON_BASE64 \
    --repo childcarefoundationug1/TACIA-CONNECT-
```

The Android workflow generates the Android platform project in CI, configures Google's Gradle plugin, validates the Firebase project and package identity, runs `flutter analyze` and `flutter test`, builds the release APK and uploads the APK with build metadata.

## Build locally

With Flutter 3.29.3 and Java 17 available:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The development phone does not need a local Flutter toolchain when using the GitHub Actions workflow.

## Firestore data model

- `users/{uid}` — private account profile; readable by the owner and trusted admins.
- `talents/{uid}` — member-controlled talent card; published cards are visible to signed-in members.
- `events/{eventId}` — organisation-published events and programmes.
- `events/{eventId}/registrations/{uid}` — one registration record per member per event; members can withdraw their own registration.
- `opportunities/{opportunityId}` — organisation-published opportunities.
- `opportunities/{opportunityId}/applications/{uid}` — member-submitted applications and administrator review status.
- `community_posts/{postId}` — member community updates, with admin moderation state.

## Known work before public launch

- Test Firestore and Storage rules in the Firebase Emulator Suite and against the actual project before deployment.
- Verify the Android build and critical flows on supported devices, including low-memory Android devices.
- Complete safeguarding, age/guardian consent, privacy policy, terms, retention, account deletion and data export processes.
- Implement trusted FCM token registration and a server-side notification sender if push notifications are required.
- Implement private messaging only with membership checks, blocking, reporting, moderation and retention controls.
- Expand event management with capacity, cancellation, attendance and organiser workflows.
- Add talent-media management with consent, validation, moderation and lifecycle controls.
- Establish administrator onboarding, least-privilege access, audit trails and account recovery.

Do not mark an item production-ready solely because its screen or Firebase collection exists.


## TACIA branding and launch animation

The original, unmodified organisational logo supplied by TACIA is used inside the app at `assets/brand/tacia_official_logo.jpg`. The selected glossy circular purple emblem at `assets/brand/tacia_connect_logo.png` is used exclusively for the Android launcher icon. The app plays the supplied `assets/brand/tacia_connect_reveal.mp4` once at launch, then opens authentication. The previous GIF animation is no longer referenced by the active app.

The Android CI workflow runs `dart run flutter_launcher_icons` after dependency resolution to generate launcher icon resources.

## Firebase account setup troubleshooting

Email/password registration requires the Email/Password provider to be enabled in Firebase Authentication. After Firebase Authentication creates a user, TACIA creates that user's private Firestore profile document. A Firestore `permission-denied` error at this stage means the deployed Firestore rules do not permit the owner to create `/users/{uid}` (or the supplied rules have not yet been deployed). The app reports Firebase Authentication errors separately from Firestore profile-creation errors. The registration flow treats the display-name update as best-effort so a failure there does not falsely imply that Firebase did not create the account. The authenticated gate then creates or retries the member profile. The actual cause of a live registration failure must still be confirmed from its Firebase error code and project configuration; source changes alone cannot enable Firebase providers or deploy Firestore rules.
