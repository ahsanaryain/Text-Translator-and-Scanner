import 'package:flutter/material.dart';

class ScannedTextActions extends StatelessWidget {
  const ScannedTextActions({
    required this.onScanAgain,
    required this.onSave,
    required this.onTranslate,
    super.key,
  });

  final VoidCallback onScanAgain;
  final VoidCallback onSave;
  final VoidCallback onTranslate;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton.icon(onPressed: onTranslate,
        icon: const Icon(Icons.translate_rounded),
        label: const Text('Translate Text')),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: onScanAgain,
          icon: const Icon(Icons.document_scanner_outlined),
          label: const Text('Scan Again'))),
        const SizedBox(width: 12),
        Expanded(child: OutlinedButton.icon(onPressed: onSave,
          icon: const Icon(Icons.bookmark_add_rounded),
          label: const Text('Save Text'))),
      ]),
    ],
  );
}
