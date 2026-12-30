import 'package:flutter/material.dart';

import '../view_models/settings_view_model.dart';
import '../widgets/settings_language_dropdown.dart';
import '../widgets/settings_section_header.dart';

class SettingsLanguageSection extends StatelessWidget {
  const SettingsLanguageSection({required this.viewModel, super.key});
  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final enabled = !viewModel.isLoadingPreferences &&
        !viewModel.isSavingPreferences;
    return Column(children: [
      const SettingsSectionHeader(icon: Icons.translate_rounded,
        title: 'Translation languages',
        description: 'Choose defaults for new translations.'),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
        children: [
          if (!enabled) const LinearProgressIndicator(),
          SettingsLanguageDropdown(label: 'From', value: viewModel.sourceLanguage,
            languages: SettingsViewModel.languages, enabled: enabled,
            onChanged: viewModel.setSourceLanguage),
          Center(child: IconButton.filledTonal(tooltip: 'Swap languages',
            onPressed: enabled ? viewModel.swapLanguages : null,
            icon: const Icon(Icons.swap_vert_rounded))),
          SettingsLanguageDropdown(label: 'To', value: viewModel.targetLanguage,
            languages: SettingsViewModel.languages, enabled: enabled,
            onChanged: viewModel.setTargetLanguage),
          const SizedBox(height: 10),
          Text(viewModel.preferenceMessage ??
              'Selections are saved on this device and used for new translations.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall),
        ],
      ))),
    ]);
  }
}
