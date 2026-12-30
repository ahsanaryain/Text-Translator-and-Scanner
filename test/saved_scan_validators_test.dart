import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/frontend/validation/saved_scan_validators.dart';

void main() {
  group('SavedScanValidators', () {
    test('validates title bounds', () {
      expect(SavedScanValidators.title(''), 'Title is required.');
      expect(SavedScanValidators.title('x'), 'Title must be at least 2 characters.');
      expect(SavedScanValidators.title('Lecture notes'), isNull);
    });

    test('validates recognized text', () {
      expect(SavedScanValidators.content(' '), 'Scanned text is required.');
      expect(SavedScanValidators.content('ab'), 'Scanned text must be at least 3 characters.');
      expect(SavedScanValidators.content('Readable OCR text'), isNull);
      expect(SavedScanValidators.content('x', minimumLength: 1), isNull);
    });

    test('restricts priority to one through five', () {
      expect(SavedScanValidators.priority('0'), 'Priority must be between 1 and 5.');
      expect(SavedScanValidators.priority('6'), 'Priority must be between 1 and 5.');
      expect(SavedScanValidators.priority('4'), isNull);
    });
  });
}
