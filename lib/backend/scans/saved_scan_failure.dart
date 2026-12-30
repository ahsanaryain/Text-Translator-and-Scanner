import 'package:cloud_firestore/cloud_firestore.dart';

class SavedScanFailure implements Exception {
  const SavedScanFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class DuplicateSavedScanFailure extends SavedScanFailure {
  const DuplicateSavedScanFailure()
    : super('A saved scan with this title already exists. Choose a different title.');
}

String friendlySavedScanError(Object error) {
  if (error is SavedScanFailure) return error.message;
  if (error is FirebaseException) return friendlyFirestoreError(error);
  return 'Something went wrong. Please try again.';
}

String friendlyFirestoreError(FirebaseException error) => switch (error.code) {
  'permission-denied' =>
    'Firestore denied access. Check the verified account, Firebase project, deployed rules, and App Check if enforced.',
  'unauthenticated' => 'Your session expired. Sign in again.',
  'unavailable' || 'network-request-failed' || 'deadline-exceeded' =>
    'Firestore is temporarily unavailable. Check your internet connection and try again.',
  'not-found' => 'This saved scan no longer exists. Refresh the list and try again.',
  'failed-precondition' => 'Firestore is not ready. Check the database setup.',
  'resource-exhausted' => 'The Firestore request limit was reached. Please wait and try again.',
  _ => 'Firestore could not complete the request. Please try again.',
};
