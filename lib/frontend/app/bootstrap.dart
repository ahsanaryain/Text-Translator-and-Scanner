import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../backend/auth/firebase_auth_service.dart';
import 'firebase_setup_error_screen.dart';
import 'translator_app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    try {
      await _activateAppCheck();
    } catch (_) {
      debugPrint('Firebase App Check could not be initialized.');
    }
    runApp(TextTranslatorScannerApp(authService: FirebaseAuthService()));
  } on FirebaseException catch (error) {
    runApp(FirebaseSetupErrorScreen(errorCode: error.code));
  } catch (_) {
    runApp(const FirebaseSetupErrorScreen());
  }
}

Future<void> _activateAppCheck() async {
  if (kIsWeb) return;
  if (defaultTargetPlatform == TargetPlatform.android) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
  } else if (defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    await FirebaseAppCheck.instance.activate(
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  }
}
