import 'package:flutter/material.dart';

import 'auth_text_field.dart';

class PasswordFormField extends StatefulWidget {
  const PasswordFormField({
    required this.controller,
    required this.label,
    required this.validator,
    required this.enabled,
    this.hint = 'At least 6 characters',
    this.textInputAction,
    this.autofillHints,
    this.onFieldSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?) validator;
  final bool enabled;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordFormField> createState() => _PasswordFormFieldState();
}

class _PasswordFormFieldState extends State<PasswordFormField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) => AuthTextField(
    controller: widget.controller,
    label: widget.label,
    hint: widget.hint,
    icon: Icons.lock_outline_rounded,
    validator: widget.validator,
    enabled: widget.enabled,
    obscureText: _obscure,
    textInputAction: widget.textInputAction,
    autofillHints: widget.autofillHints,
    onFieldSubmitted: widget.onFieldSubmitted,
    suffixIcon: IconButton(
      tooltip: _obscure ? 'Show password' : 'Hide password',
      onPressed: widget.enabled ? () => setState(() => _obscure = !_obscure) : null,
      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
    ),
  );
}
