# TACIA CONNECT implementation and launch checklist

## Implemented in this source package
- [x] Flutter application structure and TACIA brand palette
- [x] Original, unmodified TACIA organisational logo used inside the app
- [x] User-selected glossy circular TACIA logo reserved exclusively for the Android launcher icon
- [x] User-supplied 8-second TACIA Africa logo-reveal MP4 integrated as the one-time launch animation
- [x] Authentication/profile setup errors distinguish Firebase Auth failures from Firestore permission and connectivity failures; display-name update is best-effort
- [x] Firebase email/password registration, sign-in and password reset
- [x] Transaction-based member profile creation with registration-name race handling
- [x] Member profile editing and talent profile publication
- [x] Profile photograph upload to Firebase Storage
- [x] Talent discovery with category and text filtering
- [x] Published events listing, duplicate-safe registration records and member cancellation
- [x] Published opportunities listing with member application submission and withdrawal
- [x] Community publishing, live feed and owner deletion
- [x] TACIA About page with vision, mission, purpose, values and activities
- [x] Custom-claim-gated admin console for event/opportunity publishing, opportunity application review and community moderation
- [x] Firestore rules with owner/admin checks, field allowlists and field validation
- [x] Storage rules with owner-scoped writes, authenticated reads, size/MIME constraints and default-deny fallback
- [x] Firestore composite indexes for current ordered queries
- [x] GitHub Actions Android workflow with Firebase config validation, analysis, tests, APK build and artifact metadata
- [x] Basic automated tests for the TACIA brand system

## Not yet implemented or production-verified
- [ ] Verify Email/Password provider is enabled in Firebase Authentication
- [ ] Verify the Firestore database exists and deploy/test the supplied Firestore rules before member profile writes can succeed
- [ ] Firebase Authentication, Firestore and Storage service configuration verified end-to-end in the live project
- [ ] Firestore and Storage rules tested in Firebase Emulator Suite and deployed to the live project
- [ ] Administrator custom claims provisioned and tested from a trusted Admin SDK environment
- [ ] Dedicated administrator audit trail and least-privilege role management
- [ ] FCM device-token registration, notification preferences and trusted server-side send pipeline
- [ ] Private one-to-one messaging with membership checks, blocking, reporting, moderation and retention rules
- [ ] Event capacity, cancellation, attendance and organiser workflows
- [ ] Talent-media upload management, consent, validation, moderation and deletion lifecycle
- [ ] Reporting, safeguarding escalation and child-protection operations
- [ ] Privacy policy, terms, age/guardian consent flow where required, account deletion and data export
- [ ] Automated Firestore/Storage security-rules tests
- [ ] Successful GitHub Actions run and verified APK artifact
- [ ] Installation and runtime testing on supported Android devices, including low-memory devices
- [ ] Production security review and organisational acceptance testing

## Validation terminology

- **Implemented** means source code exists.
- **Static checks passed** means the available parser/linter accepted the relevant files.
- **Tested** means named automated or runtime tests actually ran and passed.
- **Built** means the configured build completed and produced a verified artifact.
- **Deployed** means the service provider confirmed deployment.
- **Production-ready** requires operational, safeguarding, privacy, security and device acceptance evidence.

No Firebase deployment or public release is implied by this checklist.
