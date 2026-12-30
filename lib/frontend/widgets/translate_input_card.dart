import 'package:flutter/material.dart';

class TranslateInputCard extends StatelessWidget {
  const TranslateInputCard({
    required this.controller,
    required this.onClear,
    super.key,
  });
  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(16), child: Column(children: [
      Row(children: [
        Expanded(child: Text('Enter text', style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700))),
        ValueListenableBuilder<TextEditingValue>(valueListenable: controller,
          builder: (_, value, __) => Text('${value.text.length}/500')),
        IconButton(tooltip: 'Clear text', onPressed: onClear,
          icon: const Icon(Icons.close_rounded)),
      ]),
      TextField(controller: controller, minLines: 7, maxLines: null,
        maxLength: 500, keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Type your text here...',
          counterText: '', border: OutlineInputBorder())),
    ]),
  ));
}
