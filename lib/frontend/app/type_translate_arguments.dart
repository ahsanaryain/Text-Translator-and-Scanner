import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_types.dart';

class TypeTranslateArguments {
  const TypeTranslateArguments({
    this.initialText,
    this.record,
    this.source = SavedScanSource.typed,
  });

  final String? initialText;
  final SavedScan? record;
  final SavedScanSource source;

  factory TypeTranslateArguments.parse(Object? value) {
    if (value is SavedScan) {
      return TypeTranslateArguments(
        initialText: value.content,
        record: value,
        source: value.source,
      );
    }
    if (value is String) return TypeTranslateArguments(initialText: value);
    if (value is! Map<Object?, Object?>) return const TypeTranslateArguments();

    final rawRecord = value['record'];
    return TypeTranslateArguments(
      initialText: value['initialText'] is String
          ? value['initialText'] as String : null,
      record: rawRecord is SavedScan ? rawRecord : null,
      source: _sourceFrom(value['source']),
    );
  }

  static SavedScanSource _sourceFrom(Object? value) {
    if (value is SavedScanSource) return value;
    for (final source in SavedScanSource.values) {
      if (source.name == value) return source;
    }
    return SavedScanSource.typed;
  }
}
