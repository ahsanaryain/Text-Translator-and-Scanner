import 'package:flutter/material.dart';

class FirebaseSetupErrorScreen extends StatelessWidget {
  const FirebaseSetupErrorScreen({this.errorCode, super.key});
  final String? errorCode;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(body: SafeArea(child: Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_rounded, color: Color(0xFFD92D20), size: 64),
          const SizedBox(height: 20),
          const Text('Firebase setup required', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Text('Add the Firebase configuration for this app and rebuild it.',
            textAlign: TextAlign.center),
          if (errorCode != null) ...[
            const SizedBox(height: 14),
            Text('Firebase error: $errorCode', textAlign: TextAlign.center),
          ],
        ]),
      ),
    )))),
  );
}
