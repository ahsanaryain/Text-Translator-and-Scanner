import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/main.dart';

void main() {
  testWidgets('Splash screen opens the Home screen', (tester) async {
    await tester.pumpWidget(const TextTranslatorScannerApp());

    expect(find.text('Text Translator\nand Scanner'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Choose an action'), findsOneWidget);

    expect(find.text('Scan Text'), findsOneWidget);

    expect(find.text('Type & Translate'), findsOneWidget);
  });
}
