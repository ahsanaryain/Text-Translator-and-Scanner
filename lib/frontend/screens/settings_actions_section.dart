import 'package:flutter/material.dart';

import '../widgets/settings_action_tile.dart';
import '../widgets/settings_section_header.dart';

class SettingsActionsSection extends StatelessWidget {
  const SettingsActionsSection({
    required this.onClearCache,
    required this.onAbout,
    required this.onHelp,
    super.key,
  });
  final VoidCallback onClearCache;
  final VoidCallback onAbout;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) => Column(children: [
    const SettingsSectionHeader(icon: Icons.tune_rounded,
      title: 'More Options', description: 'Manage storage and app information.'),
    const SizedBox(height: 12),
    Card(child: Column(children: [
      SettingsActionTile(icon: Icons.cleaning_services_outlined,
        title: 'Clear Cache', subtitle: 'Manage temporary storage', onTap: onClearCache),
      const Divider(height: 1, indent: 64),
      SettingsActionTile(icon: Icons.info_outline_rounded,
        title: 'About App', subtitle: 'Version, privacy, terms and contact details', onTap: onAbout),
      const Divider(height: 1, indent: 64),
      SettingsActionTile(icon: Icons.help_outline_rounded,
        title: 'Help & Support', subtitle: 'Get assistance with the app', onTap: onHelp),
    ])),
  ]);
}
