import 'package:flutter/material.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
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
  Widget build(BuildContext context) => Expanded(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      DropdownButton<String>(value: value, isExpanded: true,
        items: languages.map((language) => DropdownMenuItem(
          value: language, child: Text(language, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: enabled
            ? (value) { if (value != null) onChanged(value); }
            : null),
    ],
  ));
}
