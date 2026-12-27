import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  static const List<_LegalSection> _privacySections = [
    _LegalSection(
      title: 'Account information',
      body:
      'When you create an account, Firebase Authentication handles your '
          'name, email address, password sign-in and email-verification status. '
          'Your password is not saved in the app’s History records.',
    ),
    _LegalSection(
      title: 'Scans and translations',
      body:
      'Camera and gallery images are processed on the device for text '
          'recognition; image files are not uploaded to the app’s Firestore '
          'History. After a translation completes, the original text, '
          'translated text, selected languages and record timestamps are saved '
          'to your Firebase Firestore History under your account.',
    ),
    _LegalSection(
      title: 'On-device processing',
      body:
      'Text recognition and translation use on-device Google ML Kit. The '
          'first translation for a language may download a language model. '
          'Images can remain temporarily in the device app cache; Clear Cache '
          'in Settings removes temporary cache files.',
    ),
    _LegalSection(
      title: 'Access and deletion',
      body:
      'Firestore security rules restrict History access to the signed-in '
          'user’s own UID and require a verified email. You can delete an '
          'individual History item from the History screen. This app currently '
          'does not provide an in-app account-deletion control.',
    ),
    _LegalSection(
      title: 'Third-party services',
      body:
      'Firebase Authentication and Cloud Firestore provide account and '
          'History storage. Google ML Kit provides on-device text recognition '
          'and translation. Their services may process technical information '
          'needed to provide these features.',
    ),
    _LegalSection(
      title: 'Important',
      body:
      'This notice describes the current app behavior for a student '
          'project. Review it with your instructor or project owner before '
          'publishing the app as a public product.',
    ),
  ];

  static const List<_LegalSection> _termsSections = [
    _LegalSection(
      title: 'Using the app',
      body:
      'Text Translator and Scanner is provided as a utility for scanning '
          'text, translating text on-device and reviewing translation History. '
          'Use the app lawfully and only with text or images you have permission '
          'to process.',
    ),
    _LegalSection(
      title: 'OCR and translation accuracy',
      body:
      'Text recognition and machine translation may contain errors, omit '
          'content or produce an incomplete result. Review the recognized text '
          'and verify important translations independently. Do not rely on the '
          'app for medical, legal, financial, emergency or other critical '
          'decisions.',
    ),
    _LegalSection(
      title: 'Your content and History',
      body:
      'You are responsible for the content you scan or type. Completed '
          'translations are saved automatically to your private Firebase '
          'History. You may delete individual History records in the app.',
    ),
    _LegalSection(
      title: 'Availability and models',
      body:
      'Camera access, internet access for the first language-model download, '
          'device compatibility and Firebase availability may affect features. '
          'The app is provided for educational use and is not guaranteed to be '
          'available or error-free at all times.',
    ),
    _LegalSection(
      title: 'Respect others’ rights',
      body:
      'Do not scan, store or translate material unless you have the right '
          'or permission to do so. Do not use the app to violate another '
          'person’s privacy or applicable law.',
    ),
    _LegalSection(
      title: 'Project status',
      body:
      'This app is a student project. These terms are general information, '
          'not legal advice. A public release may require terms reviewed and '
          'approved by the project owner.',
    ),
  ];

  void _openDocument(
      BuildContext context, {
        required String title,
        required List<_LegalSection> sections,
      }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _LegalDocumentScreen(
          title: title,
          sections: sections,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF020617)
        : const Color(0xFFF4F9FF);
    final surfaceColor = isDark
        ? const Color(0xFF071A38)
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

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: backgroundColor,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: backgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_rounded, color: primaryText),
          ),
          title: Text(
            'About App',
            style: TextStyle(
              color: primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 112,
                        height: 112,
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? const Color(0x660078FF)
                                  : const Color(0x330078FF),
                              blurRadius: 36,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/logo_transparent.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Text Translator and Scanner',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Scan • Translate • Understand',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF087BFF),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1000235A),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Text(
                        'Scan text from an image, review it, translate it '
                            'on-device and revisit completed translations in '
                            'History.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 15,
                          height: 1.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _FeatureCard(
                            icon: Icons.document_scanner_rounded,
                            label: 'Scan',
                            color: const Color(0xFF087BFF),
                            primaryText: primaryText,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _FeatureCard(
                            icon: Icons.translate_rounded,
                            label: 'Translate',
                            color: const Color(0xFF00AFA5),
                            primaryText: primaryText,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _FeatureCard(
                            icon: Icons.history_rounded,
                            label: 'History',
                            color: const Color(0xFFFF9F1C),
                            primaryText: primaryText,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Information',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1000235A),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _AboutActionTile(
                            icon: Icons.description_outlined,
                            title: 'Terms of Service',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: () => _openDocument(
                              context,
                              title: 'Terms of Service',
                              sections: _termsSections,
                            ),
                          ),
                          Divider(color: borderColor, height: 1, indent: 64),
                          _AboutActionTile(
                            icon: Icons.privacy_tip_outlined,
                            title: 'Privacy Policy',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: () => _openDocument(
                              context,
                              title: 'Privacy Policy',
                              sections: _privacySections,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0A234A)
                            : const Color(0xFFEAF5FF),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Version 1.0.0',
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Made with Flutter',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegalSection {
  const _LegalSection({required this.title, required this.body});

  final String title;
  final String body;
}

class _LegalDocumentScreen extends StatelessWidget {
  const _LegalDocumentScreen({
    required this.title,
    required this.sections,
  });

  final String title;
  final List<_LegalSection> sections;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Text Translator and Scanner · Student project information',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            for (final section in sections) ...[
              Text(
                section.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                section.body,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.55,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.primaryText,
    required this.surfaceColor,
    required this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color primaryText;
  final Color surfaceColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 9),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutActionTile extends StatelessWidget {
  const _AboutActionTile({
    required this.icon,
    required this.title,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFDCEEFF),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Icon(
          Icons.arrow_forward_rounded,
          color: Color(0xFF087BFF),
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: primaryText,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      trailing: Icon(icon, color: secondaryText, size: 21),
    );
  }
}