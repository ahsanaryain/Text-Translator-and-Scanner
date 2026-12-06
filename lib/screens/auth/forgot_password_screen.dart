import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/auth_validators.dart';
import '../../widgets/auth_page_shell.dart';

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
  late final TextEditingController _emailController;

  bool _isLoading = false;
  String? _sentToEmail;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _sentToEmail = null;
    });

    try {
      final email = _emailController.text.trim();
      await widget.authService.sendPasswordResetEmail(email);

      if (!mounted) {
        return;
      }

      setState(() {
        _sentToEmail = email;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'If the address is registered, check your inbox for a reset link.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF067647),
          ),
        );
    } on AuthFailure catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('The reset email could not be sent. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFB42318),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successBackground = isDark
        ? const Color(0xFF073B2B)
        : const Color(0xFFECFDF3);
    final successBorder = isDark
        ? const Color(0xFF147D5A)
        : const Color(0xFFABEFC6);
    final successText = isDark
        ? const Color(0xFFB8F5D5)
        : const Color(0xFF067647);

    return AuthPageShell(
      title: 'Reset your password',
      subtitle: 'Enter your account email and we will send a reset link.',
      showBackButton: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'name@example.com',
              icon: Icons.mark_email_read_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              enabled: !_isLoading,
              validator: AuthValidators.email,
              onFieldSubmitted: (_) {
                _sendResetEmail();
              },
            ),
            if (_sentToEmail != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: successBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: successBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: successText,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'If an account exists for $_sentToEmail, a reset link will arrive shortly. Check your inbox and spam folder.',
                        style: TextStyle(
                          color: successText,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey('reset-password-button'),
              onPressed: _isLoading ? null : _sendResetEmail,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF087BFF),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF8BBEF7),
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.3,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _isLoading ? 'Sending...' : 'Send Reset Email',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _isLoading
                  ? null
                  : () {
                      Navigator.of(context).pop();
                    },
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back to Login'),
            ),
          ],
        ),
      ),
    );
  }
}
