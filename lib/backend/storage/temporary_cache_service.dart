import 'dart:io';

import 'package:path_provider/path_provider.dart';

class TemporaryCacheClearResult {
  const TemporaryCacheClearResult({required this.removed, required this.failed});

  final int removed;
  final int failed;
}

class TemporaryCacheService {
  TemporaryCacheService({Future<Directory> Function()? directoryProvider})
      : _directoryProvider = directoryProvider ?? getTemporaryDirectory;

  final Future<Directory> Function() _directoryProvider;

  Future<TemporaryCacheClearResult> clear() async {
    final directory = await _directoryProvider();
    if (!await directory.exists()) {
      return const TemporaryCacheClearResult(removed: 0, failed: 0);
    }

    var removed = 0;
    var failed = 0;
    await for (final entity in directory.list(followLinks: false)) {
      try {
        await entity.delete(recursive: true);
        removed++;
      } catch (_) {
        failed++;
      }
    }
    return TemporaryCacheClearResult(removed: removed, failed: failed);
  }
}
