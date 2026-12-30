import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:text_translator_and_scanner/backend/auth/app_user.dart';
import 'support/fake_auth_service.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('unverified user can resend and continue after verification', (tester) async {
    final auth = FakeAuthService(initialUser: const AppUser(
      uid: 'user-unverified', email: 'student@example.com',
      displayName: 'Student User', emailVerified: false))..verifyOnRefresh = true;
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    expect(find.text('Verify your email'), findsOneWidget);
    final resend = find.byKey(const ValueKey('resend-verification-button'));
    await tester.ensureVisible(resend);
    await tester.tap(resend);
    await tester.pumpAndSettle();
    expect(auth.verificationEmailSendCount, 1);
    expect(find.text('Verification email sent. Check your inbox and spam folder.'), findsOneWidget);
    final check = find.byKey(const ValueKey('check-email-verification-button'));
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.text('Choose an action'), findsOneWidget);
  });
}
