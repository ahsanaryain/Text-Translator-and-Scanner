import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../models/app_user.dart';

abstract interface class AuthService {
  AppUser? get currentUser;

  Stream<AppUser?> get userChanges;

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> sendPasswordResetEmail(String email);

  Future<void> sendEmailVerification();

  Future<bool> reloadCurrentUser();

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  AppUser? get currentUser => _toAppUser(_firebaseAuth.currentUser);

  @override
  Stream<AppUser?> get userChanges {
    return _firebaseAuth.userChanges().map(_toAppUser);
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(
          'The account could not be created. Please try again.',
        );
      }

      await user.updateDisplayName(fullName.trim());
      await user.reload();

      // Account creation should still finish if Firebase cannot send the
      // verification email; the verification screen offers a safe retry action.
      try {
        await sendEmailVerification();
      } on AuthFailure {
        // The account stays on the verification screen, where the user can retry.
        debugPrint(
          'Signup verification email could not be sent; retry is available.',
        );
      }
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_friendlyMessage(error));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'The account could not be created. Please try again.',
      );
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_friendlyMessage(error));
    } catch (_) {
      throw const AuthFailure('Login failed. Please try again.');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      // Keep the response generic even when email-enumeration protection is
      // disabled for the Firebase project.
      if (error.code == 'user-not-found') {
        return;
      }
      throw AuthFailure(_friendlyMessage(error));
    } catch (_) {
      throw const AuthFailure(
        'The reset email could not be requested. Please try again later.',
      );
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        'Please sign in again before requesting this email.',
      );
    }

    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_friendlyMessage(error));
    } catch (_) {
      throw const AuthFailure(
        'The verification email could not be sent. Please try again later.',
      );
    }
  }

  @override
  Future<bool> reloadCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return false;
      }

      await user.reload();
      await _firebaseAuth.currentUser?.getIdToken(true);
      return _firebaseAuth.currentUser?.emailVerified ?? false;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_friendlyMessage(error));
    } catch (_) {
      throw const AuthFailure(
        'The account status could not be refreshed. Please try again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_friendlyMessage(error));
    } catch (_) {
      throw const AuthFailure('Logout failed. Please try again.');
    }
  }

  AppUser? _toAppUser(User? user) {
    if (user == null) {
      return null;
    }

    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      emailVerified: user.emailVerified,
    );
  }

  String _friendlyMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'An account already exists for this email address.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'The password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'The email or password is incorrect.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support for help.';
      case 'operation-not-allowed':
        return 'Email and password login is not enabled for this app.';
      case 'too-many-requests':
        return 'Too many attempts were made. Please wait and try again.';
      case 'network-request-failed':
        return 'A network error occurred. Check your internet connection.';
      case 'requires-recent-login':
        return 'Please log in again before completing this action.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
