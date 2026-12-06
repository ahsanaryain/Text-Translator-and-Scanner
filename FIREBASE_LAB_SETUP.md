# Firebase Lab Assignment 3 — Student Setup and Evidence

Yeh repository Firebase Authentication ka complete Flutter code rakhti hai, lekin har student ka personal Firebase project aur configuration Git se intentionally separate hai.

## 1. Prerequisites

Windows terminal mein project root open karein aur verify karein:

```powershell
flutter --version
flutter doctor
```

Expected class version Flutter `3.47.2` hai. Sirf update notice ki wajah se Flutter update na karein. Is Android lab ke liye Visual Studio warning ignore ki ja sakti hai.

## 2. Firebase Console project

1. Firebase Console mein **Create a project** select karein.
2. Apna personal project name use karein, misal: `text-translator-yourname`.
3. Google Analytics is lab ke liye optional hai.
4. Project Overview mein Android icon select karein.
5. Android package name bilkul yeh enter karein:

   ```text
   com.example.text_translator_and_scanner
   ```

6. App nickname optional hai. SHA certificate Email/Password auth ke liye required nahin.
7. Android app register karein.
8. `google-services.json` download karke exactly yahan save karein:

   ```text
   android/app/google-services.json
   ```

File ka naam `google-services (1).json` ya koi aur naam na rehne dein.

## 3. Email/Password provider enable karein

Firebase Console mein:

1. **Build > Authentication** kholein.
2. **Get started** select karein.
3. **Sign-in method** tab kholein.
4. **Email/Password** provider select karein.
5. Pehla Email/Password switch enable karke **Save** karein.
6. “Email link (passwordless sign-in)” enable karna required nahin.

## 4. Flutter configuration

Android app Firebase ko native `android/app/google-services.json` se initialize karti hai. Firebase Console se apne Android app ka config file is path par rakhein; `flutterfire configure` aur `firebase init` is Android app ke liye required nahin hain. `google-services.json` personal hai aur Git mein commit nahi karna.

## 5. Clean rebuild

Configuration ke baad old run stop karein:

```powershell
flutter clean
flutter pub get
flutter run
```

Agar “No matching client found for package name” aaye to Firebase Android app package aur `android/app/build.gradle.kts` ka application ID compare karein. Dono `com.example.text_translator_and_scanner` hone chahiye.

## 6. Required real test sequence

Verification aur password-reset emails Firebase Authentication ke built-in email templates se jati hain; custom SMTP, Cloud Functions, Secret Manager, ya Blaze upgrade ki zaroorat nahin.

1. App launch karein. Splash ke baad Login screen aani chahiye.
2. **Create account** kholein.
3. Empty fields submit karke validation check karein.
4. Invalid email check karein.
5. Five-character password check karein.
6. Different Password aur Confirm Password check karein.
7. Valid Full Name, Email aur minimum six-character password se account create karein.
8. App mein **Verify your email** screen aur Firebase Authentication verification email receipt check karein.
9. Email ka **Verify email address** button tap karein; app mein wapas aa kar **I have verified** press karein.
10. Verified hone ke baad Home par entered full name/email check karein.
11. Firebase Console > Authentication > Users mein user aur email-verified status check karein.
12. App close karke dobara open karein. Verified session se Home khulna chahiye.
13. Log Out select karein, confirmation approve karein, aur Login return verify karein.
14. Galat password se login karke friendly error verify karein; phir sahi password se login karein.
15. Forgot Password se reset email maangein; inbox/spam mein Firebase Authentication reset email aur reset link verify karein.

Password ko screenshot mein visible na rakhein. Reset confirmation jaan-bujh kar generic hoti hai: account maujood ho ya na ho, app address existence disclose nahin karti.

## 7. Recommended evidence screenshots

Lab submission ke liye yeh screenshots useful hain:

1. Firebase Project Overview par registered Android app aur package name.
2. Authentication > Sign-in method par Email/Password **Enabled**.
3. Signup screen ke four fields and validation errors (required, email, short password, mismatch).
4. Verification screen (personal email blur kar sakte hain).
5. Firebase Authentication verification email template/receipt; action link aur personal email ko public screenshot mein blur karein.
6. Verified Home screen showing user name/email.
7. Authentication > Users table showing the user's email-verified status.
8. Reopened app directly on Home (verified session), logout confirmation, and returned Login screen.
9. Forgot Password generic success confirmation and Firebase Authentication reset-email receipt.

Public submission mein personal email blur karein. `google-services.json`, passwords, private keys, service-account JSON, signing keys, App Check debug tokens, PATs ya reset/verification action links kabhi screenshot/share/commit na karein.

## 8. Git safety for all teammates

Ignored personal files include:

- `android/app/google-services.json`
- `lib/firebase_options.dart`
- `ios/Runner/GoogleService-Info.plist`
- `.firebase/` and `.firebaserc`
- service-account JSON and signing keys

Har teammate apni local Firebase configuration rakhe. Commit se pehle check karein:

```powershell
git status --short
git check-ignore -v android/app/google-services.json lib/firebase_options.dart
```

Dono personal files ignore honi chahiye.

## 9. Firebase-managed verification and reset emails (no paid backend)

Signup verification and Forgot Password now use Firebase Authentication's built-in `sendEmailVerification()` and `sendPasswordResetEmail()` methods. These do not require custom Cloud Functions, Secret Manager, SMTP credentials, or a Blaze upgrade. Firebase sends its managed action emails using the project's Authentication templates.

In Firebase Console, open **Authentication > Templates** and review the **Email address verification** and **Password reset** templates. Customize the available sender name, reply-to, subject, and message fields as desired; keep Firebase's action-link placeholder intact. Set the project's public-facing name to `Text Translator and Scanner` and ensure the Firebase Auth authorized domains include the domain used by the action links.

This free path does not send through a custom SMTP sender or embed the app's own inline logo. The email uses Firebase's managed sender and template styling. App Check is separate from these email actions; configure it only if it is enabled/enforced for another Firebase product.

### Real email test

1. Create an account and check the inbox and spam folder for Firebase's verification email.
2. Open the verification link in that email, then return to the app and tap **I have verified**. That button only refreshes Firebase's status; it does not verify the address by itself.
3. In Firebase Console > Authentication > Users, confirm the user's email is marked verified.
4. Use **Forgot Password**, then open the Firebase reset email and complete the password change.

The app shows a generic reset acknowledgement so it does not reveal whether an email is registered. Never include passwords, action links, `google-services.json`, service-account keys, or other private configuration in screenshots, chat, or Git.
