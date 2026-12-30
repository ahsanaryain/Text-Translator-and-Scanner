import 'package:flutter/material.dart';

import '../content/legal_content.dart';
import '../widgets/about_feature_card.dart';
import '../widgets/about_info_section.dart';
import 'legal_document_screen.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  void _openDocument(BuildContext context, String title,
      List<LegalSection> sections) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LegalDocumentScreen(title: title, sections: sections),
    ));
  }

  void _contact(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('This build has no official support email configured.'),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About App')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: Image.asset(
        'assets/images/logo_transparent.png', width: 112, height: 112,
      )),
      const SizedBox(height: 16),
      Text('Text Translator and Scanner', textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('Scan • Translate • Understand', textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700)),
      const SizedBox(height: 18),
      const Card(child: Padding(padding: EdgeInsets.all(18), child: Text(
        'Scan text from an image, review it, translate it on-device, and revisit completed translations in History.',
        textAlign: TextAlign.center))),
      const SizedBox(height: 14),
      const Row(children: [
        Expanded(child: AboutFeatureCard(
          icon: Icons.document_scanner_rounded, label: 'Scan')),
        Expanded(child: AboutFeatureCard(
          icon: Icons.translate_rounded, label: 'Translate')),
        Expanded(child: AboutFeatureCard(
          icon: Icons.history_rounded, label: 'History')),
      ]),
      const SizedBox(height: 18),
      Text('Information', style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      AboutInfoSection(
        onTerms: () => _openDocument(
          context, 'Terms of Service', LegalContent.terms),
        onPrivacy: () => _openDocument(
          context, 'Privacy Policy', LegalContent.privacy),
        onContact: () => _contact(context),
      ),
      const SizedBox(height: 18),
      const Center(child: Text('Version 1.0.0 • Made with Flutter')),
    ]),
  );
}
