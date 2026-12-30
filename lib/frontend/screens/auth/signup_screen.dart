import 'package:flutter/material.dart';

import '../../../backend/auth/auth_service.dart';
import '../../view_models/signup_view_model.dart';
import '../../widgets/auth_page_shell.dart';
import 'signup_form.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({required this.authService, super.key});
  final AuthService authService;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  late final SignupViewModel _viewModel = SignupViewModel(widget.authService);

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final created = await _viewModel.createAccount(
      _name.text, _email.text, _password.text,
    );
    if (!mounted) return;
    if (created) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      _showError(_viewModel.errorMessage ?? 'The account could not be created.');
    }
  }

  void _showError(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message),
      backgroundColor: const Color(0xFFB42318), behavior: SnackBarBehavior.floating));

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => AuthPageShell(
      title: 'Create your account',
      subtitle: 'Sign up, then verify your email to open your account.',
      showBackButton: true,
      child: Form(key: _formKey, child: SignupForm(
        name: _name, email: _email, password: _password,
        confirmation: _confirmation, isBusy: _viewModel.isBusy,
        onSubmit: _submit, onBack: () => Navigator.of(context).pop(),
      )),
    ),
  );
}
