import 'package:flutter/material.dart';

import '../../backend/auth/auth_service.dart';
import '../screens/splash_screen.dart';
import 'auth_gate.dart';

class AppFlow extends StatefulWidget {
  const AppFlow({required this.authService, super.key});
  final AuthService authService;

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  late final Future<void> _splashDelay =
      Future<void>.delayed(const Duration(milliseconds: 2600));

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _splashDelay,
    builder: (context, snapshot) => snapshot.connectionState == ConnectionState.done
        ? AuthGate(authService: widget.authService)
        : const SplashScreen(),
  );
}
