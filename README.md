# Text Translator and Scanner

Flutter Android application with camera/gallery Latin OCR, editable recognized text, Firebase Email/Password Authentication, and user-scoped Cloud Firestore CRUD for saved scans.

## Lab Assignment 3 — Firebase Authentication

The existing semester project now contains:

- Signup with Full Name, Email, Password, and Confirm Password
- Required-field, email-format, password-length, and password-match validation
- Firebase account creation and user-friendly Firebase errors
- Login with a disabled button and loading indicator during the request
- Persistent Firebase session handling through an authentication gate
- Logged-in user name/email on Home
- Logout from Home and the shared drawer
- Firebase-managed email verification and password-reset messages using Firebase Authentication (no custom backend or SMTP)
- An email-verification screen with resend/check actions; unverified users are kept out of Home
- Authentication logic separated from screens in `lib/services/auth_service.dart`

## Personal Firebase setup (required on each student's computer)

Each group member must keep their own Firebase project and personal configuration files. These files are intentionally ignored by Git. Easy Roman Urdu mein complete Console, test, troubleshooting, screenshot, and Firebase-managed email setup steps [`FIREBASE_LAB_SETUP.md`](FIREBASE_LAB_SETUP.md) mein hain. Verification and password-reset emails use Firebase Authentication's built-in templates; no custom SMTP or billing-enabled Cloud Functions are required.

1. In Firebase Console, open the student's own project.
2. Register the Android app with package name:
   `com.example.text_translator_and_scanner`
3. Enable **Authentication > Sign-in method > Email/Password**.
4. From this Flutter project root, resolve dependencies:

   ```bash
   flutter pub get
   ```

5. Confirm that the personal file exists at:
   `android/app/google-services.json`
6. Stop any old run and perform a full rebuild:

   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

Do not run `firebase init` merely to connect the Flutter Android application. Do not commit passwords, account credentials, service-account keys, signing keys, `google-services.json`, or `firebase_options.dart`.

## Lab verification flow

1. Launch while signed out: Splash should lead to Login.
2. Open Signup and verify all validation cases.
3. Create an account and check for the Firebase-managed verification email.
4. Verify the address, return to the app, and confirm Home displays the name/email.
5. Close and reopen the app: a verified Firebase session should open Home after Splash.
6. Log out: Login should return; log in again and test an incorrect-password message.
7. Use Forgot Password and check for the Firebase-managed reset email.
8. Check the new user and its email-verification status in Firebase Console > Authentication > Users.

## Lab Assignment 4 — Cloud Firestore CRUD

The History screen now manages user-owned Saved Scans with real-time Read, validated Create, prefilled Update, and confirmed Delete flows. Search and category/status filters are included. Firestore access is isolated in `lib/services/saved_scan_repository.dart`, and `firestore.rules` restricts each user to `users/{uid}/saved_scans/{scanId}`.

Use [`FIRESTORE_LAB_ASSIGNMENT_4.md`](FIRESTORE_LAB_ASSIGNMENT_4.md) for the data schema, Firebase setup, rule deployment, validation walkthrough, and required evidence checklist. The real database, rules deployment, screenshots, and device verification must be completed against each student's Firebase project.

## Existing project boundaries

Camera/Gallery Latin OCR, editable OCR results, Copy, Firebase Authentication, and Saved Scans CRUD are implemented in the codebase. Translation output and persistent Settings remain incomplete. Firestore behavior still needs to be run and verified with a configured Firebase project before claiming a live integration.
