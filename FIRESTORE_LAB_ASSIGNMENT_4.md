# MAD Lab Assignment 4 — Firestore CRUD (Saved Scans)

This project uses the existing **History / Save Text** flow as the assignment module. A saved scan is stored under the authenticated user's UID; records are never loaded from another user's path.

## Firestore data design

Primary collection path:

```text
users/{uid}/saved_scans/{scanId}
```

| Field | Firestore type | Required / validation | Purpose |
|---|---|---|---|
| `title` | String | Required, 2–50 characters; unique per user ignoring case/repeated spaces | Record name |
| `normalizedTitle` | String | Derived from title and used for duplicate checks | Duplicate detection |
| `content` | String | Required, 3–5000 characters | Editable OCR text |
| `source` | String enum | `camera`, `gallery`, or `typed` | Where the text came from |
| `category` | String enum | `study`, `work`, `personal`, or `other` | List filter |
| `priority` | Number / integer | Required, digits only, 1–5 | Importance level |
| `isFavorite` | Boolean | Required; defaults to `false` | Favorite marker |
| `status` | String enum | `active` or `archived` | Status filter/state |
| `wordCount` | Number / integer | Derived from content | Quick text statistic |
| `createdAt` | Timestamp | Firestore server timestamp on create; preserved on edit | Creation time |
| `updatedAt` | Timestamp | Firestore server timestamp on create/update | Last update time |

The app code is organized into `lib/models/saved_scan.dart`, `lib/services/saved_scan_repository.dart`, `lib/screens/saved_scan_form_screen.dart`, and `lib/screens/history_screen.dart`. Screens use the repository; they do not call Firestore directly.

## Firebase setup (each team member)

1. Open the same personal Firebase project configured for Lab Assignment 3.
2. In **Build → Firestore Database**, create a Cloud Firestore database in **Native mode**. Select the project’s required region; the region cannot be changed after creation.
3. Keep the existing Android `google-services.json` private and locally configured. Never commit it or share credentials.
4. From the project root, resolve the Flutter dependency and run the app:

   ```bash
   flutter pub get
   flutter run
   ```

5. Deploy `firestore.rules` to the selected Firebase project. Either paste the file contents into **Firestore Database → Rules** and publish, or use Firebase CLI:

   ```bash
   npm install -g firebase-tools   # only if Firebase CLI is not installed
   firebase login
   firebase use --add
   firebase deploy --only firestore:rules
   ```

   Confirm the CLI is targeting your own Assignment 3 Firebase project before deploying. The repository's `firebase.json` points to the rules file. Do not use open/test-mode rules.

## Rollout to all three laptops

The Flutter source and `firestore.rules` should be identical on all three laptops. Firebase credentials and project selection stay local. Follow the same steps on each member's computer:

1. Start from the team's agreed code revision. Do not copy someone else's `google-services.json`, `firebase_options.dart`, `.firebaserc`, passwords or tokens.
2. Use the Firebase project configured for that member's Lab Assignment 3. In Firebase Console, confirm **Authentication → Email/Password** is enabled and create a Cloud Firestore database in **Native mode** if one does not exist.
3. Put that member's own Android `google-services.json` at `android/app/google-services.json`. This file is ignored by Git and must never be committed.
4. In the selected personal Firebase project, publish the same `firestore.rules` file. Console publishing works, or from that laptop run `firebase use --add` to select that member's project, then `firebase deploy --only firestore:rules`. Verify the selected project before deploying.
5. From the project root on that laptop, run:

   ```bash
   flutter clean
   flutter pub get
   flutter test
   flutter analyze
   flutter run
   ```

6. Create/sign in with a test account on that device and exercise Create, Read, search/filter, Update, Delete and validation. Each member's Firebase project has separate test data; records are scoped to that signed-in UID.
7. For the group PDF, agree which member's Firebase Console and device screenshots will be used as the evidence set. The other two members should still run the app and understand the same flows for the lab demonstration.

If the team instead elects to use one shared Firebase project, all three laptops must point to that same project and still use separate authenticated accounts. Do not put shared credentials or project-selection files in Git.

## CRUD and validation walkthrough

1. Sign in with Firebase Authentication; the History screen listens to `users/{currentUid}/saved_scans` in real time, newest first.
2. Select **Add saved scan** (or select **Save Text** from an OCR result). Enter a title, OCR text, category, priority, source, status and favorite setting. A successful save from History returns to the list; saving from an OCR result returns there with a success message. The submit button shows a progress indicator and is disabled while saving.
3. Test the form messages: `Title is required.`, title minimum/maximum length, `Scanned text is required.`, text minimum/maximum length, `Priority is required.`, digits-only priority, and priority range 1–5. Also try a duplicate title (case-insensitive) and confirm it is rejected.
4. Search by title/content and filter by category. The collection stream refreshes the list without restarting the app.
5. Tap a record to open its pre-filled edit screen. Change a field and save; `updatedAt` refreshes while `createdAt` is preserved.
6. Use the delete icon, cancel once, then confirm deletion. The list updates from the Firestore stream.
7. Disconnect the network or test with an account lacking permission; the app should show a clear error rather than crash.

## Security boundary

`firestore.rules` requires an authenticated request whose UID matches `{userId}` and whose Firebase ID token has `email_verified == true`. Rules validate the record schema and restrict access to `users/{uid}/saved_scans/{scanId}`. Signed-out users, unverified users, and users accessing a different UID path are denied. Record reads are scoped to the current UID in the repository as well as protected by rules.

## Required submission evidence (capture on your configured device/project)

The following evidence must come from your real app and Firebase Console; do not use mock screenshots:

- Create: completed form, saving indicator if practical, success/list item, and Firebase Console document.
- Read: real-time list, empty-state screen, search result, and category filter.
- Update: prefilled form, changed value, updated list, and changed `updatedAt` in Console.
- Delete: confirmation dialog, resulting list, and removed document in Console.
- Validation: each required, length, numeric-range, and duplicate-title message.
- Firebase Console: collection path `users/{your-auth-uid}/saved_scans`, representative document fields, and published security rules.

Include a short explanation and the essential model/repository/form snippets under the corresponding screenshots in the PDF. Redact personal emails/UIDs in public copies where appropriate; never include passwords, reset links, tokens, `google-services.json`, service-account keys or private configuration.

## Local verification limits

This workspace contains the Flutter implementation and deployable rules, but has no team's Firebase project credentials or Firestore database. Run `flutter pub get`, deploy the rules, and perform the real-device/Console walkthrough before claiming a successful Firebase integration or taking final evidence screenshots.
