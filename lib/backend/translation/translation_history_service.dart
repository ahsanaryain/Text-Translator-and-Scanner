import '../auth/auth_service.dart';
import '../scans/saved_scan.dart';
import '../scans/saved_scan_failure.dart';
import '../scans/saved_scan_repository.dart';
import '../scans/saved_scan_types.dart';

class TranslationHistoryService {
  TranslationHistoryService({
    required AuthService authService,
    SavedScanRepository? repository,
  }) : _authService = authService,
       _repository = repository;

  final AuthService _authService;
  SavedScanRepository? _repository;

  Future<TranslationHistoryResult> save({
    required SavedScan? existingRecord,
    required String input,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required SavedScanSource source,
  }) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null || uid.trim().isEmpty) {
      return const TranslationHistoryResult(needsSignIn: true);
    }
    final record = SavedScan(
      id: existingRecord?.id ?? '',
      title: existingRecord?.title ??
          '$sourceLanguage to $targetLanguage • ${DateTime.now().microsecondsSinceEpoch}',
      content: input,
      category: existingRecord?.category ?? SavedScanCategory.other,
      priority: existingRecord?.priority ?? 3,
      isFavorite: existingRecord?.isFavorite ?? false,
      status: existingRecord?.status ?? SavedScanStatus.active,
      source: existingRecord?.source ?? source,
      translatedText: translatedText,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      createdAt: existingRecord?.createdAt,
      updatedAt: existingRecord?.updatedAt,
    );
    try {
      final id = await (_repository ??= SavedScanRepository())
          .saveTranslation(uid, record);
      return TranslationHistoryResult(
        record: record.copyWith(id: id),
        wasUpdate: existingRecord?.id.trim().isNotEmpty == true,
      );
    } catch (error) {
      return TranslationHistoryResult(
        saveFailed: true,
        saveFailureMessage: friendlySavedScanError(error),
      );
    }
  }
}

class TranslationHistoryResult {
  const TranslationHistoryResult({
    this.record,
    this.needsSignIn = false,
    this.saveFailed = false,
    this.saveFailureMessage,
    this.wasUpdate = false,
  });

  final SavedScan? record;
  final bool needsSignIn;
  final bool saveFailed;
  final String? saveFailureMessage;
  final bool wasUpdate;

  String get message {
    if (needsSignIn) return 'Translation is ready; sign in to save it to History.';
    if (saveFailed) {
      final detail = saveFailureMessage;
      return detail == null
          ? 'Translation is ready, but could not be saved to History.'
          : 'Translation is ready, but History could not be saved: $detail';
    }
    return wasUpdate ? 'Translation updated in History.' : 'Translation saved to History.';
  }
}
