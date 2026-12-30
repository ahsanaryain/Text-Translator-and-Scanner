import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'app_user.dart';
import 'auth_error_mapper.dart';
import 'auth_failure.dart';
import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  AppUser? get currentUser => _toAppUser(_firebaseAuth.currentUser);

  @override
  Stream<AppUser?> get userChanges => _firebaseAuth.userChanges().map(_toAppUser);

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
        throw const AuthFailure('The account could not be created. Please try again.');
      }
      await user.updateDisplayName(fullName.trim());
      await user.reload();
      try {
        await sendEmailVerification();
      } on AuthFailure {
        debugPrint('Verification email failed; user can retry on the next screen.');
      }
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(friendlyAuthMessage(error));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure('The account could not be created. Please try again.');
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
      throw AuthFailure(friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthFailure('Login failed. Please try again.');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') {
        throw AuthFailure(friendlyAuthMessage(error));
      }
    } catch (_) {
      throw const AuthFailure('The reset email could not be requested. Please try again.');
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('Please sign in again before requesting this email.');
    }
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthFailure('The verification email could not be sent. Please try again later.');
    }
  }

  @override
  Future<bool> reloadCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return false;
      await user.reload();
      await _firebaseAuth.currentUser?.getIdToken(true);
      return _firebaseAuth.currentUser?.emailVerified ?? false;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthFailure('The account status could not be refreshed. Please try again.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthFailure('Logout failed. Please try again.');
    }
  }

  AppUser? _toAppUser(User? user) => user == null
      ? null
      : AppUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          emailVerified: user.emailVerified,
        );
}
