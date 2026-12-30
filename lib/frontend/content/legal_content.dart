class LegalSection {
  const LegalSection({required this.title, required this.body});

  final String title;
  final String body;
}

abstract final class LegalContent {
  static const privacy = <LegalSection>[
    LegalSection(
      title: 'Account information',
      body:
          'Firebase Authentication handles your name, email address, sign-in, '
          'and email-verification status. Passwords are not stored in History records.',
    ),
    LegalSection(
      title: 'Scans and translations',
      body:
          'Camera and gallery images are processed on the device for text '
          'recognition and are not uploaded to Firestore History. The app '
          'submits completed translations to account History when a verified '
          'sign-in and Firestore access are available, and reports failed saves.',
    ),
    LegalSection(
      title: 'On-device processing',
      body:
          'Text recognition and translation use Google ML Kit on-device. The '
          'first translation may download language models. Images can remain '
          'temporarily in the device cache; Clear Cache removes temporary files.',
    ),
    LegalSection(
      title: 'Access and deletion',
      body:
          'Firestore rules restrict History to the signed-in user and require '
          'a verified email. You can delete individual History entries. This '
          'app does not currently provide in-app account deletion.',
    ),
    LegalSection(
      title: 'Third-party services',
      body:
          'Firebase Authentication and Cloud Firestore provide account and '
          'History storage. Google ML Kit provides on-device text recognition '
          'and translation.',
    ),
    LegalSection(
      title: 'Important',
      body:
          'This notice describes the current behavior of a student project. '
          'Review it with the project owner before publishing the app as a '
          'public product.',
    ),
  ];

  static const terms = <LegalSection>[
    LegalSection(
      title: 'Using the app',
      body:
          'Use Text Translator and Scanner lawfully, and only with text or '
          'images you have permission to process.',
    ),
    LegalSection(
      title: 'OCR and translation accuracy',
      body:
          'Text recognition and machine translation can contain errors or omit '
          'content. Review recognized text and verify important translations '
          'independently. Do not rely on this app for medical, legal, financial, '
          'emergency, or other critical decisions.',
    ),
    LegalSection(
      title: 'Your content and History',
      body:
          'You are responsible for the content you scan or type. The app '
          'submits completed translations to private Firebase History when a '
          'verified sign-in and Firestore access are available. You may delete '
          'individual History records in the app.',
    ),
    LegalSection(
      title: 'Availability and models',
      body:
          'Camera access, the first language-model download, device '
          'compatibility, and Firebase availability can affect features. The '
          'app is for educational use and is not guaranteed to be error-free or '
          'continuously available.',
    ),
    LegalSection(
      title: 'Respect others’ rights',
      body:
          'Do not scan, store, or translate material unless you have the right '
          'or permission to do so. Do not use the app to violate another '
          'person’s privacy or applicable law.',
    ),
    LegalSection(
      title: 'Project status',
      body:
          'This is a student project. These terms are general information, not '
          'legal advice. A public release may require terms reviewed and '
          'approved by the project owner.',
    ),
  ];
}
