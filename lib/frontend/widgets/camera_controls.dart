import 'package:flutter/material.dart';

class CameraControls extends StatelessWidget {
  const CameraControls({
    required this.flashOn,
    required this.isCapturing,
    required this.canSwitch,
    required this.onFlash,
    required this.onCapture,
    required this.onSwitch,
    super.key,
  });

  final bool flashOn;
  final bool isCapturing;
  final bool canSwitch;
  final VoidCallback onFlash;
  final VoidCallback onCapture;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      IconButton.filledTonal(tooltip: 'Flash', onPressed: onFlash,
        icon: Icon(flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded)),
      GestureDetector(onTap: isCapturing ? null : onCapture,
        child: Container(width: 76, height: 76, padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4)),
          child: DecoratedBox(decoration: const BoxDecoration(shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF42D8FF), Color(0xFF087BFF)])),
            child: isCapturing
                ? const Padding(padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                : const Icon(Icons.document_scanner_rounded, color: Colors.white, size: 28))),
      ),
      IconButton.filledTonal(tooltip: 'Switch camera', onPressed: canSwitch ? onSwitch : null,
        icon: const Icon(Icons.flip_camera_android_rounded)),
    ]),
  );
}
