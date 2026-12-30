import 'dart:async';

import '../../backend/storage/temporary_cache_service.dart';
import '../../backend/translation/translation_preferences.dart';
import 'app_view_model.dart';

class SettingsViewModel extends AppViewModel {
  SettingsViewModel({
    TranslationPreferences? preferences,
    TemporaryCacheService? cacheService,
  }) : _preferences = preferences ?? TranslationPreferences(),
       _cacheService = cacheService ?? TemporaryCacheService();

  static const languages = TranslationPreferences.supportedLanguages;
  final TranslationPreferences _preferences;
  final TemporaryCacheService _cacheService;
  String sourceLanguage = 'English';
  String targetLanguage = 'Urdu';
  bool isLoadingPreferences = true;
  bool isSavingPreferences = false;
  String? preferenceMessage;

  Future<void> loadPreferences() async {
    try {
      final defaults = await _preferences.loadDefaults();
      sourceLanguage = defaults.sourceLanguage;
      targetLanguage = defaults.targetLanguage;
    } catch (_) {
      preferenceMessage = 'Using default languages. Saved preferences unavailable.';
    } finally {
      isLoadingPreferences = false;
      notifyStateChanged();
    }
  }

  Future<String> clearTemporaryCache() async {
    try {
      final result = await _cacheService.clear();
      if (result.failed > 0 && result.removed > 0) {
        return 'Some temporary files could not be removed. History was not affected.';
      }
      if (result.failed > 0) {
        return 'Could not clear temporary cache. History was not affected.';
      }
      return result.removed == 0
          ? 'Temporary cache is already empty. History was not affected.'
          : 'Temporary cache cleared. History was not affected.';
    } catch (_) {
      return 'Could not clear temporary cache. History was not affected.';
    }
  }

  void setSourceLanguage(String value) => unawaited(_save(value, targetLanguage));
  void setTargetLanguage(String value) => unawaited(_save(sourceLanguage, value));
  void swapLanguages() => unawaited(_save(targetLanguage, sourceLanguage));

  Future<void> _save(String source, String target) async {
    if (isLoadingPreferences || isSavingPreferences ||
        !languages.contains(source) || !languages.contains(target)) return;
    final previousSource = sourceLanguage;
    final previousTarget = targetLanguage;
    sourceLanguage = source;
    targetLanguage = target;
    isSavingPreferences = true;
    preferenceMessage = null;
    notifyStateChanged();
    try {
      await _preferences.saveDefaults(
        sourceLanguage: source, targetLanguage: target,
      );
      preferenceMessage = 'Default translation languages saved on this device.';
    } catch (_) {
      sourceLanguage = previousSource;
      targetLanguage = previousTarget;
      preferenceMessage = 'Could not save translation language preferences.';
    } finally {
      isSavingPreferences = false;
      notifyStateChanged();
    }
  }
}
