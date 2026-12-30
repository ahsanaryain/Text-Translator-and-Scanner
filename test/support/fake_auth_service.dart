import 'dart:async';

import 'package:text_translator_and_scanner/backend/auth/app_user.dart';
import 'package:text_translator_and_scanner/backend/auth/auth_failure.dart';
import 'package:text_translator_and_scanner/backend/auth/auth_service.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({AppUser? initialUser}) : _currentUser = initialUser;
  final _changes = StreamController<AppUser?>.broadcast();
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
  Stream<AppUser?> get userChanges => _changes.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (signInCompleter != null) await signInCompleter!.future;
    if (signInFailure != null) throw signInFailure!;
    _currentUser = AppUser(uid: 'signed-in-user', email: email.trim(),
      displayName: 'Student User', emailVerified: true);
    _changes.add(_currentUser);
  }

  @override
  Future<void> signUp({required String fullName, required String email,
    required String password}) async {
    lastSignUpName = fullName.trim();
    lastSignUpEmail = email.trim();
    _currentUser = AppUser(uid: 'new-user', email: lastSignUpEmail,
      displayName: lastSignUpName, emailVerified: false);
    _changes.add(_currentUser);
    await sendEmailVerification();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    lastResetEmail = email.trim();
  }

  @override
  Future<void> sendEmailVerification() async {
    verificationEmailSendCount++;
  }

  @override
  Future<bool> reloadCurrentUser() async {
    final user = _currentUser;
    if (user == null) return false;
    if (verifyOnRefresh && !user.emailVerified) {
      _currentUser = AppUser(uid: user.uid, email: user.email,
        displayName: user.displayName, emailVerified: true);
      _changes.add(_currentUser);
    }
    return _currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> signOut() async {
    signOutCallCount++;
    _currentUser = null;
    _changes.add(null);
  }

  Future<void> dispose() async {
    await _changes.close();
  }
}
