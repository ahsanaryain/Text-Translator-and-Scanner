import 'package:flutter/material.dart';

class DrawerBrandHeader extends StatelessWidget {
  const DrawerBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        Image.asset('assets/images/logo_transparent.png', width: 54, height: 54),
        const SizedBox(width: 12),
        Expanded(child: Text('Text Translator\nand Scanner',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800))),
      ]),
    );
  }
}
