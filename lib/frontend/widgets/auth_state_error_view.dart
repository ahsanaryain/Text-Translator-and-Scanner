import 'package:flutter/material.dart';

class AuthStateErrorView extends StatelessWidget {
  const AuthStateErrorView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.lock_reset_rounded, size: 56, color: Color(0xFFD92D20)),
          const SizedBox(height: 18),
          Text('Authentication unavailable', textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const Text('The login session could not be checked. Restart the app and verify your internet connection.',
            textAlign: TextAlign.center),
        ]),
      ),
    ))),
  );
}
