import 'package:flutter/material.dart';

class EmailVerificationContent extends StatelessWidget {
  const EmailVerificationContent({
    required this.email,
    required this.isChecking,
    required this.isSending,
    required this.isSigningOut,
    required this.feedback,
    required this.error,
    required this.onCheck,
    required this.onResend,
    required this.onSignOut,
    super.key,
  });

  final String email;
  final bool isChecking;
  final bool isSending;
  final bool isSigningOut;
  final String? feedback;
  final String? error;
  final VoidCallback onCheck;
  final VoidCallback onResend;
  final VoidCallback onSignOut;

  bool get _busy => isChecking || isSending || isSigningOut;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(Icons.mark_email_read_outlined, size: 48, color: Color(0xFF087BFF)),
      const SizedBox(height: 16),
      const Text('Verify the account email address', textAlign: TextAlign.center),
      const SizedBox(height: 6),
      SelectableText(email, textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      const Text('Open the verification link in your email, then confirm your status here.',
        textAlign: TextAlign.center),
      if (feedback != null) _message(feedback!, const Color(0xFF067647)),
      if (error != null) _message(error!, const Color(0xFFB42318)),
      const SizedBox(height: 18),
      FilledButton.icon(key: const ValueKey('check-email-verification-button'),
        onPressed: _busy ? null : onCheck,
        icon: isChecking ? const SizedBox(width: 18, height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : const Icon(Icons.verified_outlined),
        label: Text(isChecking ? 'Checking…' : 'I have verified')),
      const SizedBox(height: 8),
      OutlinedButton.icon(key: const ValueKey('resend-verification-button'),
        onPressed: _busy ? null : onResend,
        icon: isSending ? const SizedBox(width: 18, height: 18,
          child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.refresh_rounded),
        label: Text(isSending ? 'Sending…' : 'Resend verification email')),
      TextButton.icon(key: const ValueKey('verification-signout-button'),
        onPressed: _busy ? null : onSignOut,
        icon: const Icon(Icons.logout_rounded),
        label: Text(isSigningOut ? 'Signing out…' : 'Sign out')),
    ],
  );

  Widget _message(String text, Color color) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Text(text, textAlign: TextAlign.center,
      style: TextStyle(color: color, fontWeight: FontWeight.w600)),
  );
}
