import 'package:shared_preferences/shared_preferences.dart';

class TranslationPreferences {
  static const List<String> supportedLanguages = [
    'English',
    'Urdu',
    'Arabic',
    'Hindi',
    'Spanish',
    'French',
    'German',
  ];

  static const String _sourceLanguageKey = 'translation_source_language';
  static const String _targetLanguageKey = 'translation_target_language';

  Future<TranslationLanguageDefaults> loadDefaults() async {
    final preferences = await SharedPreferences.getInstance();

    final savedSource = preferences.getString(_sourceLanguageKey);
    final savedTarget = preferences.getString(_targetLanguageKey);

    return TranslationLanguageDefaults(
      sourceLanguage: supportedLanguages.contains(savedSource)
          ? savedSource!
          : 'English',
      targetLanguage: supportedLanguages.contains(savedTarget)
          ? savedTarget!
          : 'Urdu',
    );
  }

  Future<void> saveDefaults({
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (!supportedLanguages.contains(sourceLanguage) ||
        !supportedLanguages.contains(targetLanguage)) {
      throw ArgumentError('The selected translation language is unsupported.');
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_sourceLanguageKey, sourceLanguage);
    await preferences.setString(_targetLanguageKey, targetLanguage);
  }
}

class TranslationLanguageDefaults {
  const TranslationLanguageDefaults({
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  final String sourceLanguage;
  final String targetLanguage;
}