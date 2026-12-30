import 'package:flutter/material.dart';

import 'about_action_tile.dart';

class AboutInfoSection extends StatelessWidget {
  const AboutInfoSection({
    required this.onTerms,
    required this.onPrivacy,
    required this.onContact,
    super.key,
  });
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) => Card(child: Column(children: [
    AboutActionTile(icon: Icons.description_outlined,
      title: 'Terms of Service', onTap: onTerms),
    const Divider(height: 1, indent: 60),
    AboutActionTile(icon: Icons.privacy_tip_outlined,
      title: 'Privacy Policy', onTap: onPrivacy),
    const Divider(height: 1, indent: 60),
    AboutActionTile(icon: Icons.mail_outline_rounded,
      title: 'Contact Us', onTap: onContact),
  ]));
}
