import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/backend/translation/translation_history_service.dart';

void main() {
  test('reports the Firestore reason when History cannot be saved', () {
    const result = TranslationHistoryResult(
      saveFailed: true,
      saveFailureMessage: 'Firestore denied access.',
    );

    expect(
      result.message,
      'Translation is ready, but History could not be saved: Firestore denied access.',
    );
  });
}
