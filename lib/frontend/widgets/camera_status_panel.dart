import 'package:flutter/material.dart';

class CameraStatusPanel extends StatelessWidget {
  const CameraStatusPanel({this.message, this.onRetry, super.key});
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (message == null) {
      return const ColoredBox(color: Color(0xFF020617),
        child: Center(child: CircularProgressIndicator(color: Color(0xFF42D8FF))));
    }
    return ColoredBox(color: const Color(0xFF020617), child: Center(
      child: Padding(padding: const EdgeInsets.all(24), child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.no_photography_rounded, color: Color(0xFF8FBFFF), size: 56),
          const SizedBox(height: 16),
          const Text('Camera unavailable', style: TextStyle(color: Colors.white,
            fontSize: 21, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(message!, textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFB7C8E8), height: 1.45)),
          if (onRetry != null) ...[
            const SizedBox(height: 18),
            FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again')),
          ],
        ],
      )),
    ));
  }
}
