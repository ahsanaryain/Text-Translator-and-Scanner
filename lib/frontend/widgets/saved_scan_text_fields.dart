import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../backend/scans/saved_scan.dart';
import '../validation/saved_scan_validators.dart';

class SavedScanTextFields extends StatelessWidget {
  const SavedScanTextFields({
    required this.title,
    required this.content,
    required this.enabled,
    this.record,
    super.key,
  });
  final TextEditingController title;
  final TextEditingController content;
  final bool enabled;
  final SavedScan? record;

  @override
  Widget build(BuildContext context) => Column(children: [
    TextFormField(key: const ValueKey('saved-scan-title'), controller: title,
      enabled: enabled, textCapitalization: TextCapitalization.sentences,
      maxLength: 50, maxLengthEnforcement: MaxLengthEnforcement.none,
      validator: SavedScanValidators.title,
      decoration: const InputDecoration(labelText: 'Title',
        hintText: 'For example: Biology lecture notes',
        prefixIcon: Icon(Icons.title_rounded), border: OutlineInputBorder())),
    const SizedBox(height: 10),
    TextFormField(key: const ValueKey('saved-scan-content'), controller: content,
      enabled: enabled, minLines: 7, maxLines: 10, maxLength: 5000,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      validator: (value) => SavedScanValidators.content(value,
        minimumLength: record?.hasTranslation == true &&
            value?.trim() == record?.content.trim() ? 1 : 3),
      decoration: const InputDecoration(labelText: 'Scanned text',
        hintText: 'Review and correct the text before saving.',
        prefixIcon: Icon(Icons.notes_rounded), border: OutlineInputBorder(),
        alignLabelWithHint: true)),
  ]);
}
