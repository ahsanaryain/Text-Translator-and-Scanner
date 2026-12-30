import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_service.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('Forgot Password sends the address and confirms safely', (tester) async {
    final auth = FakeAuthService();
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'student@example.com');
    final submit = find.byKey(const ValueKey('reset-password-button'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(auth.lastResetEmail, 'student@example.com');
    expect(find.textContaining('If an account exists for'), findsOneWidget);
  });

  testWidgets('Forgot Password validates before calling authentication', (tester) async {
    final auth = FakeAuthService();
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    final submit = find.byKey(const ValueKey('reset-password-button'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(auth.lastResetEmail, isNull);
  });
}
