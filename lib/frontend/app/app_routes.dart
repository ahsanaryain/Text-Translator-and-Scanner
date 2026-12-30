import 'package:flutter/material.dart';

abstract final class AppRouteNames {
  static const history = '/history';
  static const settings = '/settings';
  static const about = '/about';
  static const typeTranslate = '/type-translate';
}

enum AppDestination { home, history, settings, about, typeTranslate }

void goToDestination(
  NavigatorState navigator,
  AppDestination current,
  AppDestination destination,
) {
  if (current == destination) return;
  switch (destination) {
    case AppDestination.home:
      navigator.popUntil((route) => route.isFirst);
      return;
    case AppDestination.history:
      _openPage(navigator, current, AppRouteNames.history);
      return;
    case AppDestination.settings:
      _openPage(navigator, current, AppRouteNames.settings);
      return;
    case AppDestination.about:
      navigator.pushNamed(AppRouteNames.about);
      return;
    case AppDestination.typeTranslate:
      navigator.pushNamed(AppRouteNames.typeTranslate);
      return;
  }
}

void _openPage(NavigatorState navigator, AppDestination current, String route) {
  if (current == AppDestination.home) {
    navigator.pushNamed(route);
  } else {
    navigator.pushReplacementNamed(route);
  }
}
