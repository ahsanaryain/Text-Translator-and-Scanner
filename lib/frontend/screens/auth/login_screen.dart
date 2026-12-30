import 'package:flutter/material.dart';

import '../../../backend/auth/auth_service.dart';
import '../../view_models/login_view_model.dart';
import '../../widgets/auth_page_shell.dart';
import 'forgot_password_screen.dart';
import 'login_form.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.authService, super.key});
  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final LoginViewModel _viewModel = LoginViewModel(widget.authService);

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await _viewModel.signIn(_email.text, _password.text);
    if (!mounted || ok) return;
    _showError(_viewModel.errorMessage ?? 'Login failed. Please try again.');
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _showError(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message),
      backgroundColor: const Color(0xFFB42318),
      behavior: SnackBarBehavior.floating));

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => AuthPageShell(
      title: 'Welcome back',
      subtitle: 'Log in to continue to Text Translator and Scanner.',
      child: Form(key: _formKey, child: LoginForm(
        emailController: _email,
        passwordController: _password,
        isBusy: _viewModel.isBusy,
        onSubmit: _submit,
        onForgot: () => _open(ForgotPasswordScreen(
          authService: widget.authService, initialEmail: _email.text.trim())),
        onSignup: () => _open(SignupScreen(authService: widget.authService)),
      )),
    ),
  );
}
