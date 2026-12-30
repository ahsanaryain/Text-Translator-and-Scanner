import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_service.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('signed-out user opens Signup and sees all fields', (tester) async {
    final auth = FakeAuthService();
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Full Name'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Confirm Password'), findsOneWidget);
  });

  testWidgets('valid Signup starts email verification flow', (tester) async {
    final auth = FakeAuthService();
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Student User');
    await tester.enterText(fields.at(1), 'student@example.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'secret123');
    final button = find.byKey(const ValueKey('signup-submit-button'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(auth.lastSignUpName, 'Student User');
    expect(auth.lastSignUpEmail, 'student@example.com');
    expect(auth.verificationEmailSendCount, 1);
    expect(find.text('Verify your email'), findsOneWidget);
  });

  testWidgets('Signup rejects mismatched password confirmation', (tester) async {
    final auth = FakeAuthService();
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Student User');
    await tester.enterText(fields.at(1), 'student@example.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'different123');
    final button = find.byKey(const ValueKey('signup-submit-button'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(auth.lastSignUpEmail, isNull);
  });
}
