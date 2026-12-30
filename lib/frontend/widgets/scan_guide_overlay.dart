import 'package:flutter/material.dart';

class ScanGuideOverlay extends StatelessWidget {
  const ScanGuideOverlay({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(child: Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: MediaQuery.sizeOf(context).width * 0.82,
        height: MediaQuery.sizeOf(context).width * 0.55,
        constraints: const BoxConstraints(maxWidth: 360, maxHeight: 240),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFF42D8FF), width: 2),
          borderRadius: BorderRadius.circular(18)),
        child: const Center(child: Icon(Icons.document_scanner_rounded,
          size: 42, color: Colors.white70))),
      const SizedBox(height: 16),
      const Text('Position the text inside the frame',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600,
          shadows: [Shadow(color: Colors.black87, blurRadius: 8)])),
    ]),
  ));
}
