import 'package:flutter/material.dart';

import '../view_models/type_translate_view_model.dart';
import 'language_selector.dart';

class LanguagePickerRow extends StatelessWidget {
  const LanguagePickerRow({required this.viewModel, super.key});
  final TypeTranslateViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final enabled = !viewModel.isLoadingPreferences && !viewModel.isTranslating &&
        !viewModel.isSavingHistory;
    return Row(children: [
      LanguageSelector(label: 'From', value: viewModel.sourceLanguage,
        languages: TypeTranslateViewModel.languages,
        enabled: enabled, onChanged: viewModel.setSourceLanguage),
      IconButton.filledTonal(tooltip: 'Swap languages',
        onPressed: enabled ? viewModel.swapLanguages : null,
        icon: const Icon(Icons.swap_horiz_rounded)),
      LanguageSelector(label: 'To', value: viewModel.targetLanguage,
        languages: TypeTranslateViewModel.languages,
        enabled: enabled, onChanged: viewModel.setTargetLanguage),
    ]);
  }
}
