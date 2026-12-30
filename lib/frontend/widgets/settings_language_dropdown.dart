import 'package:flutter/material.dart';

class SettingsLanguageDropdown extends StatelessWidget {
  const SettingsLanguageDropdown({
    required this.label,
    required this.value,
    required this.languages,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });
  final String label;
  final String value;
  final List<String> languages;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    items: languages.map((language) => DropdownMenuItem(
      value: language, child: Text(language))).toList(growable: false),
    onChanged: enabled
        ? (selected) { if (selected != null) onChanged(selected); }
        : null,
  );
}
