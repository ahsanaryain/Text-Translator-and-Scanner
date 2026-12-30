import 'package:flutter/material.dart';

class HelpSupportDialog extends StatelessWidget {
  const HelpSupportDialog({super.key});

  static const _entries = [
    (
      'How do I translate scanned text?',
      'Open Scan Text, take a photo or choose an image from Gallery, review '
          'the recognized text, then choose Translate.',
    ),
    (
      'Why can the first translation take longer?',
      'The on-device translation model may need to download the selected '
          'language models the first time.',
    ),
    (
      'Where are completed translations saved?',
      'Successful translations are saved to History when you are signed in '
          'with a verified account and Firestore is available.',
    ),
    (
      'What does Clear Cache remove?',
      'It removes temporary local files only. It does not delete your '
          'Firestore History entries.',
    ),
    (
      'How do I contact support?',
      'This build has no official support email configured. Use the contact '
          'channel provided by your course or project team.',
    ),
  ];

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Help & Support'),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final entry in _entries) ...[
              Text(entry.$1, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(entry.$2),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Close'),
      ),
    ],
  );
}
