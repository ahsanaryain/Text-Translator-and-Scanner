import 'package:flutter/material.dart';

enum ScanSource { camera, gallery }

Future<ScanSource?> showScanOptionsSheet(BuildContext context) {
  return showModalBottomSheet<ScanSource>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99000000),
    builder: (context) {
      return const ScanOptionsSheet();
    },
  );
}

class ScanOptionsSheet extends StatelessWidget {
  const ScanOptionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final backgroundColor = isDark
        ? const Color(0xFF07152F)
        : const Color(0xFFFFFFFF);

    final primaryText = isDark
        ? const Color(0xFFF7FAFF)
        : const Color(0xFF08204A);

    final secondaryText = isDark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);

    final borderColor = isDark
        ? const Color(0xFF1D4A88)
        : const Color(0xFFD8E8FA);

    final tileColor = isDark
        ? const Color(0xFF0B234A)
        : const Color(0xFFF4F9FF);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF46658F) : const Color(0xFFC5D3E5),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF103B78)
                      : const Color(0xFFDCEEFF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  color: Color(0xFF087BFF),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan Text',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Choose how you want to scan',
                      style: TextStyle(color: secondaryText, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: Icon(Icons.close_rounded, color: primaryText),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _ScanOptionTile(
            icon: Icons.photo_camera_rounded,
            title: 'From Camera',
            description: 'Scan text using your device camera',
            accentColor: const Color(0xFF087BFF),
            iconBackground: isDark
                ? const Color(0xFF103B78)
                : const Color(0xFFDCEEFF),
            tileColor: tileColor,
            borderColor: borderColor,
            primaryText: primaryText,
            secondaryText: secondaryText,
            onTap: () {
              Navigator.of(context).pop(ScanSource.camera);
            },
          ),
          const SizedBox(height: 12),
          _ScanOptionTile(
            icon: Icons.image_rounded,
            title: 'From Gallery',
            description: 'Choose an existing image from gallery',
            accentColor: const Color(0xFF00AFA5),
            iconBackground: isDark
                ? const Color(0xFF0A484A)
                : const Color(0xFFDDF8F5),
            tileColor: tileColor,
            borderColor: borderColor,
            primaryText: primaryText,
            secondaryText: secondaryText,
            onTap: () {
              Navigator.of(context).pop(ScanSource.gallery);
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryText,
                side: BorderSide(color: borderColor),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanOptionTile extends StatelessWidget {
  const _ScanOptionTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.iconBackground,
    required this.tileColor,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color accentColor;
  final Color iconBackground;
  final Color tileColor;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: accentColor, size: 27),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: secondaryText,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
