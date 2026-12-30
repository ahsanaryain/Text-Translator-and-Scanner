import 'package:flutter/material.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 154,
    height: 154,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(38),
      boxShadow: const [BoxShadow(color: Color(0x550078FF), blurRadius: 48, spreadRadius: 4)],
    ),
    child: Image.asset('assets/images/logo_transparent.png', fit: BoxFit.contain,
      semanticLabel: 'Text Translator and Scanner logo'),
  );
}
