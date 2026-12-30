import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/backend/translation/translation_preferences.dart';
import 'package:text_translator_and_scanner/backend/translation/translation_service.dart';
import 'package:text_translator_and_scanner/frontend/view_models/type_translate_view_model.dart';

import 'support/fake_auth_service.dart';

class FakeTranslationService extends TranslationService {
  int calls = 0;

  @override
  Future<String> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    calls++;
    return 'Hola';
  }
}

class FakeTranslationPreferences extends TranslationPreferences {
  @override
  Future<TranslationLanguageDefaults> loadDefaults() async =>
      const TranslationLanguageDefaults(
        sourceLanguage: 'English', targetLanguage: 'Spanish');

  @override
  Future<void> saveDefaults({
    required String sourceLanguage,
    required String targetLanguage,
  }) async {}
}

void main() {
  test('translates through the service and reports the sign-in history state', () async {
    final auth = FakeAuthService();
    final service = FakeTranslationService();
    final viewModel = TypeTranslateViewModel(
      authService: auth,
      translationService: service,
      preferences: FakeTranslationPreferences(),
    );
    addTearDown(auth.dispose);
    addTearDown(viewModel.dispose);

    await viewModel.loadPreferences();
    await viewModel.translate('Good morning');

    expect(service.calls, 1);
    expect(viewModel.translation, 'Hola');
    expect(viewModel.isTranslating, isFalse);
    expect(viewModel.feedbackMessage, contains('sign in'));
  });

  test('same-language translation returns the input without calling ML Kit', () async {
    final auth = FakeAuthService();
    final service = FakeTranslationService();
    final viewModel = TypeTranslateViewModel(
      authService: auth,
      translationService: service,
      preferences: FakeTranslationPreferences(),
    );
    addTearDown(auth.dispose);
    addTearDown(viewModel.dispose);

    await viewModel.loadPreferences();
    viewModel.setTargetLanguage('English');
    await viewModel.translate('Hello');

    expect(service.calls, 0);
    expect(viewModel.translation, 'Hello');
  });
}
