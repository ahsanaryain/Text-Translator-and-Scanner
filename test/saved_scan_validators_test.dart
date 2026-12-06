import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/utils/saved_scan_validators.dart';

void main() {
  group('SavedScanValidators', () {
    test('requires a title and enforces its 2 to 50 character range', () {
      expect(SavedScanValidators.title('  '), 'Title is required.');
      expect(
        SavedScanValidators.title('A'),
        'Title must be at least 2 characters.',
      );
      expect(
        SavedScanValidators.title(List.filled(51, 'x').join()),
        'Title must be 50 characters or fewer.',
      );
      expect(SavedScanValidators.title('My notes'), isNull);
    });

    test(
      'requires scanned text and enforces its 3 to 5000 character range',
      () {
        expect(SavedScanValidators.content(''), 'Scanned text is required.');
        expect(
          SavedScanValidators.content('ab'),
          'Scanned text must be at least 3 characters.',
        );
        expect(
          SavedScanValidators.content(List.filled(5001, 'x').join()),
          'Scanned text must be 5000 characters or fewer.',
        );
        expect(SavedScanValidators.content('Readable text'), isNull);
      },
    );

    test('priority must be an integer from 1 through 5', () {
      expect(SavedScanValidators.priority(''), 'Priority is required.');
      expect(
        SavedScanValidators.priority('2.5'),
        'Priority must contain numbers only.',
      );
      expect(
        SavedScanValidators.priority('0'),
        'Priority must be between 1 and 5.',
      );
      expect(
        SavedScanValidators.priority('6'),
        'Priority must be between 1 and 5.',
      );
      expect(SavedScanValidators.priority('3'), isNull);
    });
  });
}
