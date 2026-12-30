import 'package:cloud_firestore/cloud_firestore.dart';

import 'saved_scan.dart';
import 'saved_scan_failure.dart';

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

  Stream<List<SavedScan>> watchForUser(String uid) => _records(uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => SavedScan.fromMap(doc.id, doc.data()))
          .toList(growable: false));

  Future<String> create(String uid, SavedScan scan) async {
    final records = _records(uid);
    try {
      final matches = await records
          .where('normalizedTitle', isEqualTo: scan.normalizedTitle)
          .limit(1)
          .get();
      if (matches.docs.isNotEmpty) throw const DuplicateSavedScanFailure();
      final document = records.doc();
      await document.set(scan.toMap());
      return document.id;
    } on SavedScanFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirestoreError(error));
    } catch (_) {
      throw const SavedScanFailure('The saved scan could not be added. Please try again.');
    }
  }

  Future<String> saveTranslation(String uid, SavedScan scan) async {
    if (!scan.hasTranslation) {
      throw const SavedScanFailure('A completed translation is required to save history.');
    }
    if (scan.id.trim().isNotEmpty) {
      await update(uid, scan);
      return scan.id;
    }
    // Auto-generated translation titles include a timestamp, so skip the
    // duplicate-title preflight read and write the History record directly.
    final records = _records(uid);
    try {
      final document = records.doc();
      await document.set(scan.toMap());
      return document.id;
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirestoreError(error));
    } catch (_) {
      throw const SavedScanFailure('The translation could not be added to History.');
    }
  }

  Future<void> update(String uid, SavedScan scan) async {
    if (scan.id.isEmpty) {
      throw const SavedScanFailure('This saved scan cannot be updated.');
    }
    final records = _records(uid);
    try {
      final matches = await records
          .where('normalizedTitle', isEqualTo: scan.normalizedTitle)
          .limit(2)
          .get();
      if (matches.docs.any((doc) => doc.id != scan.id)) {
        throw const DuplicateSavedScanFailure();
      }
      final updates = scan.toMap()..remove('createdAt');
      if (!scan.hasTranslation) {
        updates
          ..['translatedText'] = FieldValue.delete()
          ..['sourceLanguage'] = FieldValue.delete()
          ..['targetLanguage'] = FieldValue.delete();
      }
      await records.doc(scan.id).update(updates);
    } on SavedScanFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirestoreError(error));
    } catch (_) {
      throw const SavedScanFailure('The saved scan could not be updated. Please try again.');
    }
  }

  Future<void> delete(String uid, String id) async {
    if (id.isEmpty) {
      throw const SavedScanFailure('This saved scan could not be identified.');
    }
    try {
      await _records(uid).doc(id).delete();
    } on FirebaseException catch (error) {
      throw SavedScanFailure(friendlyFirestoreError(error));
    } catch (_) {
      throw const SavedScanFailure('The saved scan could not be deleted. Please try again.');
    }
  }
}
