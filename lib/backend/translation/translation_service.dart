import 'package:flutter/foundation.dart' show debugPrint;
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationService {
  static const Map<String, TranslateLanguage> _languages = {
    'English': TranslateLanguage.english,
    'Urdu': TranslateLanguage.urdu,
    'Arabic': TranslateLanguage.arabic,
    'Hindi': TranslateLanguage.hindi,
    'Spanish': TranslateLanguage.spanish,
    'French': TranslateLanguage.french,
    'German': TranslateLanguage.german,
  };

  Future<String> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    final input = text.trim();
    if (input.isEmpty) {
      throw const FormatException('Please enter some text to translate.');
    }
    final source = _languages[sourceLanguage];
    final target = _languages[targetLanguage];
    if (source == null || target == null) {
      throw ArgumentError('The selected language is not supported.');
    }
    if (source == target) return input;

    final translator = OnDeviceTranslator(
      sourceLanguage: source,
      targetLanguage: target,
    );
    try {
      return await translator.translateText(input);
    } finally {
      try {
        await translator.close();
      } catch (error) {
        debugPrint('Translation model cleanup failed: $error');
      }
    }
  }

}
