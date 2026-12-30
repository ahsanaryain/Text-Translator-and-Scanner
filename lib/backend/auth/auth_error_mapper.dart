import 'package:firebase_auth/firebase_auth.dart';

String friendlyAuthMessage(FirebaseAuthException error) => switch (error.code) {
  'email-already-in-use' => 'An account already exists for this email address.',
  'invalid-email' => 'Please enter a valid email address.',
  'weak-password' => 'The password is too weak. Use at least 6 characters.',
  'user-not-found' || 'wrong-password' || 'invalid-credential' =>
    'The email or password is incorrect.',
  'user-disabled' => 'This account has been disabled. Contact support for help.',
  'operation-not-allowed' => 'Email and password login is not enabled for this app.',
  'too-many-requests' => 'Too many attempts were made. Please wait and try again.',
  'network-request-failed' => 'A network error occurred. Check your internet connection.',
  'requires-recent-login' => 'Please log in again before completing this action.',
  _ => 'Authentication failed. Please try again.',
};
