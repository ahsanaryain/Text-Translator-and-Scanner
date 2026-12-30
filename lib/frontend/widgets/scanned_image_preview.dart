import 'dart:io';

import 'package:flutter/material.dart';

class ScannedImagePreview extends StatelessWidget {
  const ScannedImagePreview({required this.path, super.key});
  final String path;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(height: 190, width: double.infinity,
      child: Image.file(File(path), fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: Color(0xFFEAF5FF),
          child: Center(child: Icon(Icons.image_not_supported_outlined, size: 42)),
        ),
      ),
    ),
  );
}
