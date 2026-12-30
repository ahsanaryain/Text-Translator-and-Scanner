import 'package:flutter/material.dart';

class ResetSuccessMessage extends StatelessWidget {
  const ResetSuccessMessage({required this.email, super.key});
  final String email;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.check_circle_outline_rounded, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(
          'If an account exists for $email, a reset link will arrive shortly. Check your inbox and spam folder.',
          style: const TextStyle(height: 1.4),
        )),
      ]),
    );
  }
}
