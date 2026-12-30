import 'package:flutter/material.dart';

class AuthLogoutDialog {
  AuthLogoutDialog._();

  static Future<bool> confirm(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(Icons.logout_rounded),
            title: const Text('Log out?'),
            content: const Text('Your current session will end on this device.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Log Out'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
