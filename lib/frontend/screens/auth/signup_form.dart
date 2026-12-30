import 'package:flutter/material.dart';

import '../../validation/auth_validators.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/password_form_field.dart';

class SignupForm extends StatelessWidget {
  const SignupForm({
    required this.name,
    required this.email,
    required this.password,
    required this.confirmation,
    required this.isBusy,
    required this.onSubmit,
    required this.onBack,
    super.key,
  });

  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController confirmation;
  final bool isBusy;
  final VoidCallback onSubmit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => AutofillGroup(child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AuthTextField(controller: name, label: 'Full Name',
        hint: 'Enter your complete name', icon: Icons.person_outline_rounded,
        keyboardType: TextInputType.name, textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name], enabled: !isBusy,
        validator: AuthValidators.fullName),
      const SizedBox(height: 12),
      AuthTextField(controller: email, label: 'Email', hint: 'name@example.com',
        icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.email], enabled: !isBusy,
        validator: AuthValidators.email),
      const SizedBox(height: 12),
      PasswordFormField(controller: password, label: 'Password', enabled: !isBusy,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.newPassword],
        validator: AuthValidators.password),
      const SizedBox(height: 12),
      PasswordFormField(controller: confirmation, label: 'Confirm Password',
        hint: 'Enter the same password again', enabled: !isBusy,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.newPassword],
        validator: (value) => AuthValidators.confirmPassword(value, password.text),
        onFieldSubmitted: (_) => onSubmit()),
      const SizedBox(height: 14),
      const Text('We will send a secure verification link to your email.'),
      const SizedBox(height: 18),
      FilledButton(key: const ValueKey('signup-submit-button'),
        onPressed: isBusy ? null : onSubmit,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        child: isBusy
            ? const SizedBox(key: ValueKey('signup-progress'), width: 22, height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4))
            : const Text('Create Account', key: ValueKey('signup-label'))),
      TextButton(onPressed: isBusy ? null : onBack,
        child: const Text('Already have an account? Log in')),
    ],
  ));
}
