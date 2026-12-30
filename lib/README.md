# Flutter source layout

This directory is organized around a small MVVM boundary:

- `frontend/` contains app navigation, screens, reusable widgets, view models, theme, and form validation.
- `backend/` contains Firebase Auth and Firestore adapters, saved-scan/history data access, camera/gallery OCR, and on-device ML Kit translation services.
- `main.dart` starts the app through `frontend/app/bootstrap.dart`.

Screens render state and forward user actions to a view model. View models own screen state and call backend services or repositories; Flutter `ChangeNotifier` and `ListenableBuilder` connect the two layers.

The `backend/` folder is the client-side data and device-integration layer; the app does not include a separately hosted server. Firebase Auth/Firestore and on-device ML Kit OCR/translation are accessed through named adapters. Translation language models may download on first use and are reused locally afterward.

Keep Dart files focused and at or below 150 lines. When a screen grows, move a coherent widget, model, validation rule, or operation into a descriptively named file in the appropriate layer rather than leaving an oversized screen file.
