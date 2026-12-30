import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/backend/storage/temporary_cache_service.dart';

void main() {
  test('clears temporary entries without touching other directories', () async {
    final directory = await Directory.systemTemp.createTemp('translator-cache-');
    addTearDown(() => directory.delete(recursive: true));
    final cached = File('${directory.path}/scan.tmp');
    await cached.writeAsString('temporary');

    final service = TemporaryCacheService(
      directoryProvider: () async => directory,
    );
    final result = await service.clear();

    expect(result.removed, 1);
    expect(result.failed, 0);
    expect(await cached.exists(), isFalse);
  });
}
