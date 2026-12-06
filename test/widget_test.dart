import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/main.dart';
import 'package:text_translator_and_scanner/models/app_user.dart';
import 'package:text_translator_and_scanner/services/auth_service.dart';

void main() {
  testWidgets('authenticated user reaches Home and opens Scan Text options', (
    tester,
  ) async {
    final authService = FakeAuthService(
      initialUser: const AppUser(
        uid: 'user-1',
        email: 'ahsan@example.com',
        displayName: 'Muhammad Ahsan Iqbal',
        emailVerified: true,
      ),
    );
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));

    expect(find.text('Text Translator\nand Scanner'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Muhammad Ahsan Iqbal'), findsOneWidget);
    expect(find.text('ahsan@example.com'), findsOneWidget);
    expect(find.text('Choose an action'), findsOneWidget);

    await tester.ensureVisible(find.text('Scan Text'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan Text'));
    await tester.pumpAndSettle();

    expect(find.text('From Camera'), findsOneWidget);
    expect(find.text('From Gallery'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('signed-out user sees Login then all Signup fields', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Full Name'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      findsOneWidget,
    );
  });

  testWidgets(
    'valid Signup sends verification email and opens verification flow',
    (tester) async {
      final authService = FakeAuthService();
      addTearDown(authService.dispose);

      await tester.pumpWidget(
        TextTranslatorScannerApp(authService: authService),
      );
      await tester.pump(const Duration(milliseconds: 2700));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Student User');
      await tester.enterText(fields.at(1), 'student@example.com');
      await tester.enterText(fields.at(2), 'secret123');
      await tester.enterText(fields.at(3), 'secret123');
      final signupButton = find.byKey(const ValueKey('signup-submit-button'));
      await tester.ensureVisible(signupButton);
      await tester.pumpAndSettle();
      await tester.tap(signupButton);
      await tester.pumpAndSettle();

      expect(authService.lastSignUpName, 'Student User');
      expect(authService.lastSignUpEmail, 'student@example.com');
      expect(authService.verificationEmailSendCount, 1);
      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.text('student@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'unverified user can resend email and continue after verification',
    (tester) async {
      final authService = FakeAuthService(
        initialUser: const AppUser(
          uid: 'unverified-user',
          email: 'student@example.com',
          displayName: 'Student User',
          emailVerified: false,
        ),
      )..verifyOnRefresh = true;
      addTearDown(authService.dispose);

      await tester.pumpWidget(
        TextTranslatorScannerApp(authService: authService),
      );
      await tester.pump(const Duration(milliseconds: 2700));
      await tester.pumpAndSettle();

      expect(find.text('Verify your email'), findsOneWidget);
      final resendButton = find.byKey(
        const ValueKey('resend-verification-button'),
      );
      await tester.ensureVisible(resendButton);
      await tester.pumpAndSettle();
      await tester.tap(resendButton);
      await tester.pumpAndSettle();
      expect(authService.verificationEmailSendCount, 1);
      expect(
        find.text('Verification email sent. Check your inbox and spam folder.'),
        findsOneWidget,
      );

      final checkButton = find.byKey(
        const ValueKey('check-email-verification-button'),
      );
      await tester.ensureVisible(checkButton);
      await tester.pumpAndSettle();
      await tester.tap(checkButton);
      await tester.pumpAndSettle();

      expect(find.text('Choose an action'), findsOneWidget);
    },
  );

  testWidgets('Login disables submit button while Firebase request runs', (
    tester,
  ) async {
    final authService = FakeAuthService();
    final signInCompleter = Completer<void>();
    authService.signInCompleter = signInCompleter;
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pump();

    expect(find.byKey(const ValueKey('login-progress')), findsOneWidget);
    final disabledButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('login-submit-button')),
    );
    expect(disabledButton.onPressed, isNull);

    signInCompleter.complete();
    await tester.pumpAndSettle();

    expect(find.text('Choose an action'), findsOneWidget);
  });

  testWidgets('Login displays a clear wrong-credential message', (
    tester,
  ) async {
    final authService = FakeAuthService()
      ..signInFailure = const AuthFailure(
        'The email or password is incorrect.',
      );
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'wrong-password');
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Logout ends the fake session and returns to Login', (
    tester,
  ) async {
    final authService = FakeAuthService(
      initialUser: const AppUser(
        uid: 'user-1',
        email: 'student@example.com',
        displayName: 'Student User',
        emailVerified: true,
      ),
    );
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    final logoutButton = find.byKey(const ValueKey('home-logout-button'));
    await tester.ensureVisible(logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
    await tester.pumpAndSettle();

    expect(authService.signOutCallCount, 1);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Forgot Password sends reset email and confirms success', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'student@example.com');
    await tester.tap(find.byKey(const ValueKey('reset-password-button')));
    await tester.pumpAndSettle();

    expect(authService.lastResetEmail, 'student@example.com');
    expect(find.textContaining('If an account exists for'), findsOneWidget);
  });

  testWidgets('Forgot Password validates email before sending', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.tap(find.byKey(const ValueKey('reset-password-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(authService.lastResetEmail, isNull);
  });

  testWidgets('Signup rejects mismatched password confirmation', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await tester.pumpWidget(TextTranslatorScannerApp(authService: authService));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Husnain Test');
    await tester.enterText(fields.at(1), 'husnain@example.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'different123');

    final signupButton = find.byKey(const ValueKey('signup-submit-button'));
    await tester.ensureVisible(signupButton);
    await tester.pumpAndSettle();
    await tester.tap(signupButton);
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(authService.lastSignUpEmail, isNull);
  });
}

class FakeAuthService implements AuthService {
  FakeAuthService({AppUser? initialUser}) : _currentUser = initialUser;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser;
  Completer<void>? signInCompleter;
  AuthFailure? signInFailure;
  String? lastResetEmail;
  String? lastSignUpName;
  String? lastSignUpEmail;
  int signOutCallCount = 0;
  int verificationEmailSendCount = 0;
  bool verifyOnRefresh = false;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get userChanges => _controller.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (signInCompleter != null) {
      await signInCompleter!.future;
    }

    if (signInFailure != null) {
      throw signInFailure!;
    }

    _currentUser = AppUser(
      uid: 'signed-in-user',
      email: email.trim(),
      displayName: 'Student User',
      emailVerified: true,
    );
    _controller.add(_currentUser);
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    lastSignUpName = fullName.trim();
    lastSignUpEmail = email.trim();
    _currentUser = AppUser(
      uid: 'new-user',
      email: lastSignUpEmail,
      displayName: lastSignUpName,
      emailVerified: false,
    );
    _controller.add(_currentUser);
    await sendEmailVerification();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    lastResetEmail = email.trim();
  }

  @override
  Future<void> sendEmailVerification() async {
    verificationEmailSendCount += 1;
  }

  @override
  Future<bool> reloadCurrentUser() async {
    final user = _currentUser;
    if (user == null) {
      return false;
    }

    if (verifyOnRefresh && !user.emailVerified) {
      _currentUser = AppUser(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        emailVerified: true,
      );
      _controller.add(_currentUser);
    }

    return _currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> signOut() async {
    signOutCallCount += 1;
    _currentUser = null;
    _controller.add(null);
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
