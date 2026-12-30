import 'package:flutter/material.dart';

import '../widgets/settings_section_header.dart';

class SettingsHistorySection extends StatelessWidget {
  const SettingsHistorySection({super.key});

  @override
  Widget build(BuildContext context) => Column(children: [
    const SettingsSectionHeader(
      icon: Icons.history_rounded,
      title: 'History',
      description: 'Review saved scans and completed translations.',
    ),
    const SizedBox(height: 12),
    const Card(child: ListTile(
      leading: Icon(Icons.cloud_done_outlined),
      title: Text('Translations are submitted automatically'),
      subtitle: Text(
        'History requires a verified sign-in and available Firestore access. '
        'The app reports when a save fails.',
      ),
    )),
  ]);
}
