import 'package:flutter/material.dart';

import '../../backend/auth/auth_service.dart';
import '../screens/about_app_screen.dart';
import '../screens/history_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/type_translate_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_scope.dart';
import 'app_flow.dart';
import 'app_routes.dart';

class TextTranslatorScannerApp extends StatelessWidget {
  const TextTranslatorScannerApp({required this.authService, super.key});
  final AuthService authService;

  @override
  Widget build(BuildContext context) => AuthScope(
    authService: authService,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Text Translator and Scanner',
      themeMode: ThemeMode.system,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      routes: {
        AppRouteNames.history: (_) => const HistoryScreen(),
        AppRouteNames.settings: (_) => const SettingsScreen(),
        AppRouteNames.about: (_) => const AboutAppScreen(),
        AppRouteNames.typeTranslate: (context) => TypeTranslateScreen.fromArguments(
          ModalRoute.of(context)?.settings.arguments,
        ),
      },
      home: AppFlow(authService: authService),
    ),
  );
}
