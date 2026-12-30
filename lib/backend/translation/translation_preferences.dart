import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class TranslationPreferences {
  static const supportedLanguages = [
    'English', 'Urdu', 'Arabic', 'Hindi', 'Spanish', 'French', 'German',
  ];

  static const _sourceKey = 'translation_source_language';
  static const _targetKey = 'translation_target_language';

  Future<TranslationLanguageDefaults> loadDefaults() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_sourceKey);
    final target = preferences.getString(_targetKey);
    return TranslationLanguageDefaults(
      sourceLanguage: supportedLanguages.contains(source) ? source! : 'English',
      targetLanguage: supportedLanguages.contains(target) ? target! : 'Urdu',
    );
  }

  Future<void> saveDefaults({
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (!supportedLanguages.contains(sourceLanguage) ||
        !supportedLanguages.contains(targetLanguage)) {
      throw ArgumentError('The selected language is not supported.');
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_sourceKey, sourceLanguage);
    await preferences.setString(_targetKey, targetLanguage);
  }

  void saveDefaultsInBackground(String sourceLanguage, String targetLanguage) =>
      unawaited(saveDefaults(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      ).catchError((_) {}));
}

class TranslationLanguageDefaults {
  const TranslationLanguageDefaults({
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  final String sourceLanguage;
  final String targetLanguage;
}
