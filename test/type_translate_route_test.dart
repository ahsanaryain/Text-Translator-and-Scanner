import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/backend/scans/saved_scan.dart';
import 'package:text_translator_and_scanner/backend/scans/saved_scan_types.dart';
import 'package:text_translator_and_scanner/frontend/screens/type_translate_screen.dart';

void main() {
  final record = SavedScan(
    id: 'scan-1',
    title: 'Saved text',
    content: 'Good morning',
    category: SavedScanCategory.study,
    priority: 3,
    isFavorite: false,
    status: SavedScanStatus.active,
    source: SavedScanSource.gallery,
  );

  test('opens a saved History record as a translation route argument', () {
    final screen = TypeTranslateScreen.fromArguments(record);
    expect(screen.historyRecord, same(record));
    expect(screen.initialText, record.content);
    expect(screen.initialSource, SavedScanSource.gallery);
  });

  test('accepts text and typed or string scan-source route arguments', () {
    final text = TypeTranslateScreen.fromArguments('Hello there');
    final map = TypeTranslateScreen.fromArguments(<String, Object?>{
      'initialText': 'Bonjour',
      'source': 'gallery',
    });
    expect(text.initialText, 'Hello there');
    expect(map.initialText, 'Bonjour');
    expect(map.initialSource, SavedScanSource.gallery);
  });
}
