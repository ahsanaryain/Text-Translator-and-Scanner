import 'package:flutter/material.dart';

import '../../../backend/auth/auth_service.dart';
import '../../validation/auth_validators.dart';
import '../../view_models/forgot_password_view_model.dart';
import '../../widgets/auth_page_shell.dart';
import '../../widgets/auth_text_field.dart';
import 'reset_success_message.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    required this.authService,
    this.initialEmail = '',
    super.key,
  });
  final AuthService authService;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  late final ForgotPasswordViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail);
    _viewModel = ForgotPasswordViewModel(widget.authService);
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_viewModel.isBusy || !(_formKey.currentState?.validate() ?? false)) return;
    final sent = await _viewModel.sendResetLink(_email.text);
    if (!mounted || sent) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_viewModel.errorMessage ?? 'Please try again.'),
      backgroundColor: const Color(0xFFB42318),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  void dispose() {
    _email.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => AuthPageShell(
      title: 'Reset your password',
      subtitle: 'Enter your account email and we will send a reset link.',
      showBackButton: true,
      child: Form(key: _formKey, child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(controller: _email, label: 'Email',
            hint: 'name@example.com', icon: Icons.mark_email_read_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            enabled: !_viewModel.isBusy, validator: AuthValidators.email,
            onFieldSubmitted: (_) => _submit()),
          if (_viewModel.sentToEmail != null) ...[
            const SizedBox(height: 16),
            ResetSuccessMessage(email: _viewModel.sentToEmail!),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(key: const ValueKey('reset-password-button'),
            onPressed: _viewModel.isBusy ? null : _submit,
            icon: _viewModel.isBusy
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.3))
                : const Icon(Icons.send_rounded),
            label: Text(_viewModel.isBusy ? 'Sending...' : 'Send Reset Email')),
          TextButton.icon(onPressed: _viewModel.isBusy
              ? null : () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded), label: const Text('Back to Login')),
        ],
      )),
    ),
  );
}
