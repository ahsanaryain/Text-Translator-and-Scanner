import 'app_view_model.dart';

import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_repository.dart';
import '../../backend/scans/saved_scan_types.dart';

class SavedScanFormViewModel extends AppViewModel {
  SavedScanFormViewModel({
    required this.uid,
    required SavedScanRepository repository,
    this.record,
    this.initialSource = SavedScanSource.typed,
  }) : _repository = repository,
       category = record?.category ?? SavedScanCategory.study,
       source = record?.source ?? initialSource,
       status = record?.status ?? SavedScanStatus.active,
       isFavorite = record?.isFavorite ?? false;

  final String uid;
  final SavedScan? record;
  final SavedScanSource initialSource;
  final SavedScanRepository _repository;
  SavedScanCategory category;
  SavedScanSource source;
  SavedScanStatus status;
  bool isFavorite;
  bool isSaving = false;
  bool get isEditing => record != null;

  void setCategory(SavedScanCategory value) {
    category = value;
    notifyStateChanged();
  }

  void setSource(SavedScanSource value) {
    source = value;
    notifyStateChanged();
  }

  void setStatus(SavedScanStatus value) {
    status = value;
    notifyStateChanged();
  }

  void setFavorite(bool value) {
    isFavorite = value;
    notifyStateChanged();
  }

  Future<void> save({
    required String title,
    required String content,
    required int priority,
  }) async {
    if (isSaving) return;
    isSaving = true;
    notifyStateChanged();
    final original = record;
    final keepsTranslation = original?.hasTranslation == true &&
        original!.content.trim() == content.trim();
    final scan = SavedScan(
      id: original?.id ?? '',
      title: title.trim(),
      content: content.trim(),
      category: category,
      priority: priority,
      isFavorite: isFavorite,
      status: status,
      source: source,
      translatedText: keepsTranslation ? original?.translatedText : null,
      sourceLanguage: keepsTranslation ? original?.sourceLanguage : null,
      targetLanguage: keepsTranslation ? original?.targetLanguage : null,
      createdAt: record?.createdAt,
      updatedAt: record?.updatedAt,
    );
    try {
      if (isEditing) {
        await _repository.update(uid, scan);
      } else {
        await _repository.create(uid, scan);
      }
    } finally {
      isSaving = false;
      notifyStateChanged();
    }
  }
}
