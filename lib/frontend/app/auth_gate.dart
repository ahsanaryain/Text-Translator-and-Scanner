import 'package:flutter/material.dart';

import '../../backend/auth/auth.dart';
import '../screens/auth/email_verification_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home_screen.dart';
import '../widgets/auth_state_error_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({required this.authService, super.key});
  final AuthService authService;

  @override
  Widget build(BuildContext context) => StreamBuilder<AppUser?>(
    stream: authService.userChanges,
    initialData: authService.currentUser,
    builder: (context, snapshot) {
      if (snapshot.hasError) return const AuthStateErrorView();
      final user = snapshot.data;
      if (user == null) return LoginScreen(authService: authService);
      if (!user.emailVerified) {
        return EmailVerificationScreen(authService: authService, user: user);
      }
      return const HomeScreen();
    },
  );
}
