import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/frontend/app/translator_app.dart';

import 'fake_auth_service.dart';

Future<void> pumpReadyApp(WidgetTester tester, FakeAuthService authService) async {
  await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
  await tester.pump(const Duration(milliseconds: 2700));
  // Advance one frame for the splash timer/FutureBuilder transition. Avoid
  // pumpAndSettle here: an indeterminate splash indicator can keep scheduling
  // frames and make widget tests hang before reaching the screen under test.
  await tester.pump();
}
