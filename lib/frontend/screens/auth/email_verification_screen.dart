import 'package:flutter/material.dart';

import '../../../backend/auth/app_user.dart';
import '../../../backend/auth/auth_service.dart';
import '../../view_models/email_verification_view_model.dart';
import '../../widgets/auth_page_shell.dart';
import 'email_verification_content.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    required this.authService,
    required this.user,
    super.key,
  });
  final AuthService authService;
  final AppUser user;

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  late final EmailVerificationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EmailVerificationViewModel(widget.authService);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => AuthPageShell(
      title: 'Verify your email',
      subtitle: 'One quick step helps keep your account secure.',
      child: EmailVerificationContent(
        email: widget.user.email?.trim().isNotEmpty == true
            ? widget.user.email!.trim() : 'your email address',
        isChecking: _viewModel.isChecking,
        isSending: _viewModel.isSending,
        isSigningOut: _viewModel.isSigningOut,
        feedback: _viewModel.feedback,
        error: _viewModel.errorMessage,
        onCheck: _viewModel.checkVerification,
        onResend: _viewModel.resendEmail,
        onSignOut: _viewModel.signOut,
      ),
    ),
  );
}
