import 'package:firebase_auth/firebase_auth.dart';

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

      await credential.user?.updateDisplayName(fullName.trim());
      await credential.user?.reload();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_friendlyMessage(error));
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
      throw AuthFailure(_friendlyMessage(error));
    } catch (_) {
      throw const AuthFailure(
        'The reset email could not be sent. Please try again.',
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
