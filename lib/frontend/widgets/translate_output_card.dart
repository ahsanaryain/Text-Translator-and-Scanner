import 'package:flutter/material.dart';

class TranslateOutputCard extends StatelessWidget {
  const TranslateOutputCard({
    required this.translation,
    required this.language,
    required this.rightToLeft,
    required this.onCopy,
    super.key,
  });
  final String translation;
  final String language;
  final bool rightToLeft;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(16), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text('Translation', style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700))),
          Text(language, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
          IconButton(tooltip: 'Copy translation', onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded)),
        ]),
        Container(constraints: const BoxConstraints(minHeight: 150),
          alignment: Alignment.topLeft, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14)),
          child: translation.trim().isEmpty
              ? Text('Your translation will appear here...',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))
              : SelectableText(translation, textDirection: rightToLeft
                  ? TextDirection.rtl : TextDirection.ltr)),
      ],
    ),
  ));
}
