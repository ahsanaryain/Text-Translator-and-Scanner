import 'package:flutter/material.dart';

class HomeActionCard extends StatelessWidget {
  const HomeActionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: onTap, child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 25, backgroundColor: color.withValues(alpha: 0.13),
          foregroundColor: color, child: Icon(icon, size: 26)),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 7),
        Text(description, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        Row(children: [Text('Get started', style: TextStyle(color: color,
          fontWeight: FontWeight.w700)), const Spacer(), Icon(Icons.arrow_forward_rounded, color: color)]),
      ]),
    )),
  );
}
