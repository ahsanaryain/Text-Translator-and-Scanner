import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/main.dart';

void main() {
  testWidgets('Firebase setup and Scan Text options work', (tester) async {
    await tester.pumpWidget(
      const TextTranslatorScannerApp(
        projectId: 'test-firebase-project',
      ),
    );

    expect(
      find.text('Firebase Initialized Successfully'),
      findsOneWidget,
    );
    expect(find.text('test-firebase-project'), findsOneWidget);

    await tester.tap(find.text('Open Application'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Text Translator\nand Scanner'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Choose an action'), findsOneWidget);

    await tester.ensureVisible(find.text('Scan Text'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scan Text'));
    await tester.pumpAndSettle();

    expect(find.text('From Camera'), findsOneWidget);
    expect(find.text('From Gallery'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });
}