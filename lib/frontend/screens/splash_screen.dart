import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/splash_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark),
      child: Scaffold(body: Container(width: double.infinity, height: double.infinity,
        decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF020617), Color(0xFF061C47)]
              : const [Color(0xFFF9FCFF), Color(0xFFEAF5FF)],
        )),
        child: SafeArea(child: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.78, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SplashLogo(),
              const SizedBox(height: 28),
              Text('Text Translator\nand Scanner', textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              const Text('Scan • Translate • Understand'),
              const SizedBox(height: 26),
              const SizedBox(width: 112, child: LinearProgressIndicator(minHeight: 4)),
            ]),
          ),
        ))),
      )),
    );
  }
}
