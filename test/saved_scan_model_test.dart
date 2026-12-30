import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/backend/scans/saved_scan.dart';
import 'package:text_translator_and_scanner/backend/scans/saved_scan_types.dart';

void main() {
  group('SavedScan', () {
    test('normalizes a title and derives word count', () {
      const scan = SavedScan(id: '', title: ' Biology  Notes ',
        content: 'Cell structure and function', category: SavedScanCategory.study,
        priority: 3, isFavorite: false, status: SavedScanStatus.active,
        source: SavedScanSource.gallery);
      expect(scan.normalizedTitle, 'biology notes');
      expect(scan.wordCount, 4);
    });

    test('serializes fields and Firestore timestamps', () {
      const scan = SavedScan(id: '', title: 'OCR Notes',
        content: 'Recognized words from an image.', category: SavedScanCategory.personal,
        priority: 4, isFavorite: true, status: SavedScanStatus.archived,
        source: SavedScanSource.camera);
      final map = scan.toMap();
      expect(map['title'], 'OCR Notes');
      expect(map['normalizedTitle'], 'ocr notes');
      expect(map['category'], 'personal');
      expect(map['priority'], 4);
      expect(map['isFavorite'], isTrue);
      expect(map['status'], 'archived');
      expect(map['source'], 'camera');
      expect(map['wordCount'], 5);
      expect(map['createdAt'], isA<FieldValue>());
      expect(map['updatedAt'], isA<FieldValue>());
    });

    test('serializes and restores translation metadata as a complete set', () {
      const scan = SavedScan(
        id: '', title: 'Travel phrases', content: 'Good morning',
        category: SavedScanCategory.personal, priority: 2, isFavorite: false,
        status: SavedScanStatus.active, source: SavedScanSource.typed,
        translatedText: 'Buenos días', sourceLanguage: 'English',
        targetLanguage: 'Spanish',
      );
      final map = scan.toMap();
      expect(map['translatedText'], 'Buenos días');
      expect(map['sourceLanguage'], 'English');
      expect(map['targetLanguage'], 'Spanish');
      final restored = SavedScan.fromMap('translation-1', map);
      expect(restored.hasTranslation, isTrue);
      expect(restored.translatedText, 'Buenos días');
      expect(restored.sourceLanguage, 'English');
      expect(restored.targetLanguage, 'Spanish');
    });

    test('rejects partial translation metadata', () {
      const scan = SavedScan(
        id: '', title: 'Incomplete', content: 'Some text',
        category: SavedScanCategory.other, priority: 3, isFavorite: false,
        status: SavedScanStatus.active, source: SavedScanSource.typed,
        translatedText: 'Some translated text',
      );
      expect(scan.toMap, throwsStateError);
    });

    test('restores enum fields and Firestore timestamps', () {
      final created = DateTime.utc(2026, 10, 12, 9);
      final updated = DateTime.utc(2026, 10, 12, 10);
      final scan = SavedScan.fromMap('scan-123', {
        'title': 'Lecture', 'content': 'A short OCR passage',
        'category': 'study', 'priority': 2, 'isFavorite': true,
        'status': 'active', 'source': 'gallery',
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
      });
      expect(scan.id, 'scan-123');
      expect(scan.category, SavedScanCategory.study);
      expect(scan.priority, 2);
      expect(scan.isFavorite, isTrue);
      expect(scan.status, SavedScanStatus.active);
      expect(scan.source, SavedScanSource.gallery);
      expect(scan.createdAt?.isAtSameMomentAs(created), isTrue);
      expect(scan.updatedAt?.isAtSameMomentAs(updated), isTrue);
    });
  });
}
