import 'package:flutter/material.dart';

import '../widgets/scan_option_tile.dart';

enum ScanSource { camera, gallery }

Future<ScanSource?> showScanOptionsSheet(BuildContext context) =>
    showModalBottomSheet<ScanSource>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const ScanOptionsSheet(),
    );

class ScanOptionsSheet extends StatelessWidget {
  const ScanOptionsSheet({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 42, height: 5,
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(8))),
      const SizedBox(height: 18),
      Text('Choose how you want to scan',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 14),
      ScanOptionTile(icon: Icons.photo_camera_rounded, title: 'From Camera',
        description: 'Capture text with your device camera.', color: const Color(0xFF087BFF),
        onTap: () => Navigator.of(context).pop(ScanSource.camera)),
      ScanOptionTile(icon: Icons.image_rounded, title: 'From Gallery',
        description: 'Choose an existing image to recognize.', color: const Color(0xFF00AFA5),
        onTap: () => Navigator.of(context).pop(ScanSource.gallery)),
      TextButton(onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel')),
    ]),
  );
}
