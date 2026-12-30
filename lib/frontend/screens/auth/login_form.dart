import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../validation/auth_validators.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/password_form_field.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    required this.emailController,
    required this.passwordController,
    required this.isBusy,
    required this.onSubmit,
    required this.onForgot,
    required this.onSignup,
    super.key,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isBusy;
  final VoidCallback onSubmit;
  final VoidCallback onForgot;
  final VoidCallback onSignup;

  @override
  Widget build(BuildContext context) => AutofillGroup(child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AuthTextField(controller: emailController, label: 'Email',
        hint: 'name@example.com', icon: Icons.email_outlined,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.username, AutofillHints.email],
        enabled: !isBusy, validator: AuthValidators.email),
      const SizedBox(height: 14),
      PasswordFormField(controller: passwordController, label: 'Password',
        hint: 'Enter your password', enabled: !isBusy,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.password],
        validator: (value) => AuthValidators.password(value, enforceMinimum: false),
        onFieldSubmitted: (_) => onSubmit()),
      Align(alignment: Alignment.centerRight,
        child: TextButton(onPressed: isBusy ? null : onForgot,
          child: const Text('Forgot Password?'))),
      const SizedBox(height: 6),
      FilledButton(key: const ValueKey('login-submit-button'),
        onPressed: isBusy ? null : onSubmit,
        style: FilledButton.styleFrom(backgroundColor: AppColors.blue,
          foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54)),
        child: isBusy
            ? const SizedBox(key: ValueKey('login-progress'), width: 22, height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4))
            : const Text('Log In', key: ValueKey('login-label'))),
      const SizedBox(height: 16),
      Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center,
        children: [const Text('New to the app?'), TextButton(onPressed: isBusy ? null : onSignup,
          child: const Text('Create account'))]),
    ],
  ));
}
