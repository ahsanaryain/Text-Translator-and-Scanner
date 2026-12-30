import 'package:flutter/material.dart';

class DrawerDestinationTile extends StatelessWidget {
  const DrawerDestinationTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        onTap: onTap,
        selected: selected,
        selectedTileColor: colors.primaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, color: selected ? colors.primary : null),
        title: Text(label, style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
