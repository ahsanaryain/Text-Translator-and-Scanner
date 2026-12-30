import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:text_translator_and_scanner/backend/auth/app_user.dart';
import 'support/fake_auth_service.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('authenticated user opens Scan Text options', (tester) async {
    final auth = FakeAuthService(initialUser: const AppUser(
      uid: 'user-1', email: 'ahsan@example.com',
      displayName: 'Muhammad Ahsan Iqbal', emailVerified: true));
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    expect(find.text('Muhammad Ahsan Iqbal'), findsNothing);
    expect(find.text('ahsan@example.com'), findsNothing);
    await tester.ensureVisible(find.text('Scan Text'));
    await tester.tap(find.text('Scan Text'));
    await tester.pumpAndSettle();
    expect(find.text('From Camera'), findsOneWidget);
    expect(find.text('From Gallery'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('profile details are shown in the navigation drawer', (tester) async {
    final auth = FakeAuthService(initialUser: const AppUser(
      uid: 'user-1', email: 'ahsan@example.com',
      displayName: 'Muhammad Ahsan Iqbal', emailVerified: true));
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    await tester.tap(find.byKey(const ValueKey('open-navigation-drawer')));
    await tester.pumpAndSettle();
    expect(find.text('Muhammad Ahsan Iqbal'), findsOneWidget);
    expect(find.text('ahsan@example.com'), findsOneWidget);
    expect(find.text('Verified account'), findsOneWidget);
  });

  testWidgets('logout from the drawer ends the session and returns to Login', (tester) async {
    final auth = FakeAuthService(initialUser: const AppUser(
      uid: 'user-2', email: 'student@example.com',
      displayName: 'Student User', emailVerified: true));
    addTearDown(auth.dispose);
    await pumpReadyApp(tester, auth);
    await tester.tap(find.byKey(const ValueKey('open-navigation-drawer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-logout-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
    await tester.pumpAndSettle();
    expect(auth.signOutCallCount, 1);
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
