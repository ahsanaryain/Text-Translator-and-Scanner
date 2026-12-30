import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewSurface extends StatelessWidget {
  const CameraPreviewSurface({required this.controller, super.key});
  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final size = controller.value.previewSize;
    if (size == null) return const ColoredBox(color: Colors.black);
    return SizedBox.expand(child: FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(width: size.height, height: size.width,
        child: CameraPreview(controller)),
    ));
  }
}
