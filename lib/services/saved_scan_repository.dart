import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/saved_scan.dart';

class SavedScanRepository {
  SavedScanRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _records(String uid) {
    if (uid.trim().isEmpty) {
      throw const SavedScanFailure('Please sign in to access saved scans.');
    }

    return _firestore.collection('users').doc(uid).collection('saved_scans');
  }

  Stream<List<SavedScan>> watchForUser(String uid) {
    try {
      return _records(uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
            .map(
              (document) => SavedScan.fromMap(document.id, document.data()),
        )
            .toList(growable: false),
      );
    } on SavedScanFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirebaseMessage(error));
    } catch (_) {
      throw const SavedScanFailure(
        'History could not be loaded. Please try again.',
      );
    }
  }

  /// Creates a record and returns its Firestore document ID.
  Future<String> create(String uid, SavedScan scan) async {
    final records = _records(uid);

    try {
      final matches = await records
          .where('normalizedTitle', isEqualTo: scan.normalizedTitle)
          .limit(1)
          .get();

      if (matches.docs.isNotEmpty) {
        throw const DuplicateSavedScanFailure();
      }

      final document = records.doc();
      await document.set(scan.toMap());
      return document.id;
    } on SavedScanFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirebaseMessage(error));
    } catch (_) {
      throw const SavedScanFailure(
        'The History record could not be created. Please try again.',
      );
    }
  }

  /// Creates a new translation record, or updates the existing History record
  /// when [scan.id] already identifies a document.
  ///
  /// Returns the document ID so the translation screen can keep updating the
  /// same record after the first successful translation.
  Future<String> saveTranslation(String uid, SavedScan scan) async {
    if (!scan.hasTranslation) {
      throw const SavedScanFailure(
        'A completed translation is required before saving to History.',
      );
    }

    if (scan.id.trim().isEmpty) {
      return create(uid, scan);
    }

    await update(uid, scan);
    return scan.id;
  }

  Future<void> update(String uid, SavedScan scan) async {
    if (scan.id.trim().isEmpty) {
      throw const SavedScanFailure('This History record cannot be updated.');
    }

    final records = _records(uid);

    try {
      final matches = await records
          .where('normalizedTitle', isEqualTo: scan.normalizedTitle)
          .limit(2)
          .get();

      if (matches.docs.any((document) => document.id != scan.id)) {
        throw const DuplicateSavedScanFailure();
      }

      final updates = scan.toMap()..remove('createdAt');
      await records.doc(scan.id).update(updates);
    } on SavedScanFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirebaseMessage(error));
    } catch (_) {
      throw const SavedScanFailure(
        'The History record could not be updated. Please try again.',
      );
    }
  }

  Future<void> delete(String uid, String id) async {
    if (id.trim().isEmpty) {
      throw const SavedScanFailure('This History record could not be identified.');
    }

    try {
      await _records(uid).doc(id).delete();
    } on SavedScanFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirebaseMessage(error));
    } catch (_) {
      throw const SavedScanFailure(
        'The History record could not be deleted. Please try again.',
      );
    }
  }

  static String friendlyMessage(Object error) {
    if (error is SavedScanFailure) {
      return error.message;
    }

    if (error is FirebaseException) {
      return friendlyFirebaseMessage(error);
    }

    return 'Something went wrong. Please try again.';
  }

  static String friendlyFirebaseMessage(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' || 'unauthenticated' =>
      'Access was denied. Sign in again and check the Firestore security rules.',
      'unavailable' || 'network-request-failed' || 'deadline-exceeded' =>
      'Firestore is temporarily unavailable. Check your internet connection and try again.',
      'not-found' =>
      'This History record no longer exists. Refresh the list and try again.',
      'failed-precondition' =>
      'Firestore is not ready. Check that the database and required setup are enabled.',
      'resource-exhausted' =>
      'The Firestore request limit was reached. Please wait and try again.',
      _ => 'Firestore could not complete the request. Please try again.',
    };
  }
}

class SavedScanFailure implements Exception {
  const SavedScanFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class DuplicateSavedScanFailure extends SavedScanFailure {
  const DuplicateSavedScanFailure()
      : super(
    'A History record with this title already exists. Choose a different title.',
  );
}