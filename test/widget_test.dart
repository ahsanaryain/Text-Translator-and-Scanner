import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/main.dart';

void main() {
  testWidgets('Splash screen displays app branding', (tester) async {
    await tester.pumpWidget(const TextTranslatorScannerApp());

    await tester.pump(const Duration(milliseconds: 2300));

    expect(find.text('Text Translator\nand Scanner'), findsOneWidget);

    expect(find.text('Scan  •  Translate  •  Understand'), findsOneWidget);
  });
}
