import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'models/saved_scan.dart';
import 'screens/about_app_screen.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/type_translate_screen.dart';
import 'services/auth_service.dart';
import 'widgets/app_navigation.dart';
import 'widgets/auth_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    try {
      await _activateAppCheck();
    } catch (_) {
      // Keep sign-in available when App Check is not configured for this device.
      debugPrint('Firebase App Check could not be initialized.');
    }
    runApp(TextTranslatorScannerApp(authService: FirebaseAuthService()));
  } on FirebaseException catch (error) {
    runApp(FirebaseSetupErrorApp(errorCode: error.code));
  } catch (_) {
    runApp(const FirebaseSetupErrorApp());
  }
}

Future<void> _activateAppCheck() async {
  if (kIsWeb) {
    return;
  }

  if (defaultTargetPlatform == TargetPlatform.android) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
    return;
  }

  if (defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    await FirebaseAppCheck.instance.activate(
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  }
}

SavedScanSource _savedScanSourceFrom(Object? value) {
  if (value is SavedScanSource) {
    return value;
  }

  if (value is String) {
    for (final source in SavedScanSource.values) {
      if (source.name == value) {
        return source;
      }
    }
  }

  return SavedScanSource.typed;
}

class TextTranslatorScannerApp extends StatelessWidget {
  const TextTranslatorScannerApp({required this.authService, super.key});

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      authService: authService,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Text Translator and Scanner',
        themeMode: ThemeMode.system,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        routes: {
          AppRouteNames.history: (context) {
            return const HistoryScreen();
          },
          AppRouteNames.settings: (context) {
            return const SettingsScreen();
          },
          AppRouteNames.about: (context) {
            return const AboutAppScreen();
          },
          AppRouteNames.typeTranslate: (context) {
            final arguments = ModalRoute.of(context)?.settings.arguments;

            if (arguments is SavedScan) {
              return TypeTranslateScreen(
                initialText: arguments.content,
                historyRecord: arguments,
                initialSource: arguments.source,
              );
            }

            if (arguments is Map<String, Object?>) {
              final initialText = arguments['initialText'];
              return TypeTranslateScreen(
                initialText: initialText is String ? initialText : null,
                initialSource: _savedScanSourceFrom(arguments['source']),
              );
            }

            return TypeTranslateScreen(
              initialText: arguments is String ? arguments : null,
            );
          },
        },
        home: AppFlow(authService: authService),
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF087BFF),
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      inputDecorationTheme: const InputDecorationTheme(errorMaxLines: 2),
    );
  }
}

class AppFlow extends StatefulWidget {
  const AppFlow({required this.authService, super.key});

  final AuthService authService;

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  Timer? _splashTimer;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();

    _splashTimer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) {
        return;
      }

      setState(() {
        _showSplash = false;
      });
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: _showSplash
          ? const SplashScreen(key: ValueKey('splash-screen'))
          : AuthGate(
        key: const ValueKey('auth-gate'),
        authService: widget.authService,
      ),
    );
  }
}

class FirebaseSetupErrorApp extends StatelessWidget {
  const FirebaseSetupErrorApp({this.errorCode, super.key});

  final String? errorCode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase Setup Required',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087BFF)),
      ),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: Color(0xFFD92D20),
                      size: 64,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Firebase setup required',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Add this student’s google-services.json to android/app, '
                          'then rebuild the Android app.',
                      textAlign: TextAlign.center,
                      style: TextStyle(height: 1.5),
                    ),
                    if (errorCode != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Firebase error: $errorCode',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFB42318),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}