import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:text_translator_and_scanner/backend/auth/auth_failure.dart';
import 'support/fake_auth_service.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('Login disables submit while authentication is pending', (tester) async {
    final auth = FakeAuthService();
    final pending = Completer<void>();
    auth.signInCompleter = pending;
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.ensureVisible(find.byKey(const ValueKey('login-submit-button')));
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pump();
    expect(find.byKey(const ValueKey('login-progress')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(
      const ValueKey('login-submit-button'))).onPressed, isNull);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Choose an action'), findsOneWidget);
  });

  testWidgets('Login shows a friendly wrong-credential message', (tester) async {
    final auth = FakeAuthService()..signInFailure = const AuthFailure(
      'The email or password is incorrect.');
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'wrong-password');
    await tester.ensureVisible(find.byKey(const ValueKey('login-submit-button')));
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
  });
}
