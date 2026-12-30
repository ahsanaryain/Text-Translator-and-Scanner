import 'package:flutter/material.dart';

class ScannedTextEditor extends StatelessWidget {
  const ScannedTextEditor({
    required this.controller,
    required this.onChanged,
    super.key,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(children: [
        Expanded(child: Text('Recognized text',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
        ValueListenableBuilder<TextEditingValue>(valueListenable: controller,
          builder: (_, value, __) => Text('${value.text.length} characters')),
      ]),
      const SizedBox(height: 10),
      TextField(controller: controller, onChanged: onChanged,
        minLines: 8, maxLines: null, keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Recognized text appears here...',
          border: OutlineInputBorder())),
      const SizedBox(height: 8),
      const Text('Review and edit the recognized text before copying or saving it.'),
    ],
  );
}
