import 'package:flutter/material.dart';

class ScanOptionTile extends StatelessWidget {
  const ScanOptionTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      minVerticalPadding: 12,
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color, child: Icon(icon)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(description),
      trailing: const Icon(Icons.chevron_right_rounded),
    ),
  );
}
