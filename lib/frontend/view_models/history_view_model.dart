import 'app_view_model.dart';

import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_failure.dart';
import '../../backend/scans/saved_scan_repository.dart';
import '../../backend/scans/saved_scan_types.dart';

class HistoryViewModel extends AppViewModel {
  HistoryViewModel({SavedScanRepository? repository})
    : _repository = repository ?? SavedScanRepository();

  final SavedScanRepository _repository;
  String? uid;
  Stream<List<SavedScan>>? recordsStream;
  String searchQuery = '';
  SavedScanCategory? categoryFilter;
  SavedScanStatus? statusFilter;
  final Set<String> deletingIds = {};
  String? errorMessage;

  void setUser(String? value) {
    if (uid == value) return;
    uid = value;
    recordsStream = value == null ? null : _repository.watchForUser(value);
    notifyStateChanged();
  }

  void updateSearch(String value) {
    searchQuery = value;
    notifyStateChanged();
  }

  void setCategory(SavedScanCategory? value) {
    categoryFilter = value;
    notifyStateChanged();
  }

  void setStatus(SavedScanStatus? value) {
    statusFilter = value;
    notifyStateChanged();
  }

  List<SavedScan> filter(List<SavedScan> records) {
    final query = searchQuery.trim().toLowerCase();
    return records.where((record) {
      final matchesQuery = query.isEmpty ||
          record.title.toLowerCase().contains(query) ||
          record.content.toLowerCase().contains(query) ||
          (record.translatedText?.toLowerCase().contains(query) ?? false) ||
          (record.sourceLanguage?.toLowerCase().contains(query) ?? false) ||
          (record.targetLanguage?.toLowerCase().contains(query) ?? false);
      return matchesQuery &&
          (categoryFilter == null || record.category == categoryFilter) &&
          (statusFilter == null || record.status == statusFilter);
    }).toList(growable: false);
  }

  void retry() {
    final currentUid = uid;
    if (currentUid == null) return;
    recordsStream = _repository.watchForUser(currentUid);
    notifyStateChanged();
  }

  Future<bool> delete(SavedScan record) async {
    final currentUid = uid;
    if (currentUid == null) {
      errorMessage = 'Please sign in again to delete this saved scan.';
      notifyStateChanged();
      return false;
    }
    deletingIds.add(record.id);
    errorMessage = null;
    notifyStateChanged();
    try {
      await _repository.delete(currentUid, record.id);
      return true;
    } catch (error) {
      errorMessage = friendlySavedScanError(error);
      return false;
    } finally {
      deletingIds.remove(record.id);
      notifyStateChanged();
    }
  }
}
