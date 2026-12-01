import 'package:flutter/widgets.dart';

import '../services/auth_service.dart';

class AuthScope extends InheritedWidget {
  const AuthScope({required this.authService, required super.child, super.key});

  final AuthService authService;

  static AuthService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();

    assert(scope != null, 'AuthScope was not found above this context.');

    return scope!.authService;
  }

  @override
  bool updateShouldNotify(AuthScope oldWidget) {
    return oldWidget.authService != authService;
  }
}
