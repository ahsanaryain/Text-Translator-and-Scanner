import 'package:flutter/material.dart';

abstract final class AppColors {
  static const blue = Color(0xFF087BFF);
  static const teal = Color(0xFF00AFA5);
  static const navy = Color(0xFF08204A);
  static const muted = Color(0xFF55708F);
}

ThemeData buildAppTheme(Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(errorMaxLines: 2),
  );
}
