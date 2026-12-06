import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../home_screen.dart';
import 'email_verification_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({required this.authService, super.key});

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: authService.userChanges,
      initialData: authService.currentUser,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _AuthStateErrorScreen();
        }

        final user = snapshot.data;
        if (user != null) {
          if (user.emailVerified) {
            return const HomeScreen(key: ValueKey('home-screen'));
          }

          return EmailVerificationScreen(
            key: const ValueKey('email-verification-screen'),
            authService: authService,
            user: user,
          );
        }

        return LoginScreen(
          key: const ValueKey('login-screen'),
          authService: authService,
        );
      },
    );
  }
}

class _AuthStateErrorScreen extends StatelessWidget {
  const _AuthStateErrorScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_reset_rounded,
                    size: 56,
                    color: Color(0xFFD92D20),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Authentication unavailable',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'The login session could not be checked. Restart the app and verify your internet connection.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
