import '../../backend/auth/auth_service.dart';
import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_repository.dart';
import '../../backend/scans/saved_scan_types.dart';
import '../../backend/translation/translation_history_service.dart';
import '../../backend/translation/translation_preferences.dart';
import '../../backend/translation/translation_service.dart';
import 'app_view_model.dart';

class TypeTranslateViewModel extends AppViewModel {
  TypeTranslateViewModel({
    required AuthService authService,
    SavedScanRepository? repository,
    TranslationService? translationService,
    TranslationHistoryService? historyService,
    TranslationPreferences? preferences,
    SavedScan? historyRecord,
    this.initialSource = SavedScanSource.typed,
  }) : _translationService = translationService ?? TranslationService(),
       _historyService = historyService ?? TranslationHistoryService(
         authService: authService, repository: repository),
       _preferences = preferences ?? TranslationPreferences(),
       _historyRecord = historyRecord,
       sourceLanguage = _supports(historyRecord?.sourceLanguage)
           ? historyRecord!.sourceLanguage! : 'English',
       targetLanguage = _supports(historyRecord?.targetLanguage)
           ? historyRecord!.targetLanguage! : 'Urdu',
       translation = historyRecord?.translatedText ?? '',
       isLoadingPreferences = !_supports(historyRecord?.sourceLanguage) ||
           !_supports(historyRecord?.targetLanguage);

  static const languages = TranslationPreferences.supportedLanguages;
  static bool _supports(String? value) => languages.contains(value);

  final TranslationService _translationService;
  final TranslationHistoryService _historyService;
  final TranslationPreferences _preferences;
  final SavedScanSource initialSource;
  SavedScan? _historyRecord;
  String sourceLanguage;
  String targetLanguage;
  String translation;
  bool isTranslating = false;
  bool isSavingHistory = false;
  bool isLoadingPreferences;
  String? errorMessage;
  String? feedbackMessage;

  bool get usesRightToLeftText => targetLanguage == 'Urdu' || targetLanguage == 'Arabic';

  Future<void> loadPreferences() async {
    if (!isLoadingPreferences) return;
    try {
      final defaults = await _preferences.loadDefaults();
      if (!_supports(_historyRecord?.sourceLanguage)) sourceLanguage = defaults.sourceLanguage;
      if (!_supports(_historyRecord?.targetLanguage)) targetLanguage = defaults.targetLanguage;
    } catch (_) {
      // English and Urdu remain usable if local preferences are unavailable.
    } finally {
      isLoadingPreferences = false;
      notifyStateChanged();
    }
  }

  void setSourceLanguage(String value) => _setLanguage(value, isSource: true);
  void setTargetLanguage(String value) => _setLanguage(value, isSource: false);

  void _setLanguage(String value, {required bool isSource}) {
    if (isTranslating || isSavingHistory || isLoadingPreferences || !_supports(value)) return;
    if (isSource) {
      sourceLanguage = value;
    } else {
      targetLanguage = value;
    }
    translation = '';
    _preferences.saveDefaultsInBackground(sourceLanguage, targetLanguage);
    notifyStateChanged();
  }

  void swapLanguages() {
    if (isTranslating || isSavingHistory || isLoadingPreferences) return;
    final previous = sourceLanguage;
    sourceLanguage = targetLanguage;
    targetLanguage = previous;
    translation = '';
    _preferences.saveDefaultsInBackground(sourceLanguage, targetLanguage);
    notifyStateChanged();
  }

  void clearTranslation() {
    translation = '';
    errorMessage = null;
    feedbackMessage = null;
    notifyStateChanged();
  }

  Future<void> translate(String value) async {
    final input = value.trim();
    if (input.isEmpty) {
      errorMessage = 'Please enter some text to translate.';
      notifyStateChanged();
      return;
    }
    if (isTranslating || isSavingHistory || isLoadingPreferences) return;
    isTranslating = true;
    translation = '';
    errorMessage = null;
    feedbackMessage = null;
    notifyStateChanged();
    try {
      translation = sourceLanguage == targetLanguage ? input :
          await _translationService.translate(text: input,
            sourceLanguage: sourceLanguage, targetLanguage: targetLanguage);
    } catch (_) {
      errorMessage = 'Translation failed. Check your connection; first use '
          'may take longer while the language model downloads.';
      isTranslating = false;
      notifyStateChanged();
      return;
    }

    isTranslating = false;
    isSavingHistory = true;
    feedbackMessage = 'Translation is ready. Saving it to History…';
    notifyStateChanged();
    try {
      final result = await _historyService.save(
        existingRecord: _historyRecord, input: input, translatedText: translation,
        sourceLanguage: sourceLanguage, targetLanguage: targetLanguage,
        source: initialSource,
      );
      _historyRecord = result.record ?? _historyRecord;
      feedbackMessage = result.message;
    } catch (_) {
      feedbackMessage = 'Translation is ready, but could not be saved to History.';
    } finally {
      isSavingHistory = false;
      notifyStateChanged();
    }
  }

}
