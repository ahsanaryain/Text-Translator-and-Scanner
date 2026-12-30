import 'package:cloud_firestore/cloud_firestore.dart';

import 'saved_scan_types.dart';

class SavedScan {
  const SavedScan({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.priority,
    required this.isFavorite,
    required this.status,
    required this.source,
    this.translatedText,
    this.sourceLanguage,
    this.targetLanguage,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final SavedScanCategory category;
  final int priority;
  final bool isFavorite;
  final SavedScanStatus status;
  final SavedScanSource source;
  final String? translatedText;
  final String? sourceLanguage;
  final String? targetLanguage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get normalizedTitle => normalizeTitle(title);
  bool get hasTranslation => translatedText?.trim().isNotEmpty == true &&
      sourceLanguage?.trim().isNotEmpty == true &&
      targetLanguage?.trim().isNotEmpty == true;
  bool get hasAnyTranslationData => translatedText != null ||
      sourceLanguage != null || targetLanguage != null;
  int get wordCount => content.trim().isEmpty
      ? 0
      : content.trim().split(RegExp(r'\s+')).length;

  static String normalizeTitle(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ');

  Map<String, dynamic> toMap() {
    if (hasAnyTranslationData && !hasTranslation) {
      throw StateError('Translation text and both language names are required together.');
    }
    final data = <String, dynamic>{
      'title': title.trim(),
      'normalizedTitle': normalizedTitle,
      'content': content.trim(),
      'category': category.name,
      'priority': priority,
      'isFavorite': isFavorite,
      'status': status.name,
      'source': source.name,
      'wordCount': wordCount,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (hasTranslation) {
      data
        ..['translatedText'] = translatedText!.trim()
        ..['sourceLanguage'] = sourceLanguage!.trim()
        ..['targetLanguage'] = targetLanguage!.trim();
    }
    return data;
  }

  SavedScan copyWith({
    String? id,
    String? title,
    String? content,
    SavedScanCategory? category,
    int? priority,
    bool? isFavorite,
    SavedScanStatus? status,
    SavedScanSource? source,
    String? translatedText,
    String? sourceLanguage,
    String? targetLanguage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SavedScan(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    category: category ?? this.category,
    priority: priority ?? this.priority,
    isFavorite: isFavorite ?? this.isFavorite,
    status: status ?? this.status,
    source: source ?? this.source,
    translatedText: translatedText ?? this.translatedText,
    sourceLanguage: sourceLanguage ?? this.sourceLanguage,
    targetLanguage: targetLanguage ?? this.targetLanguage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory SavedScan.fromMap(String id, Map<String, dynamic> map) {
    final rawPriority = map['priority'];
    return SavedScan(
      id: id,
      title: map['title'] is String ? map['title'] as String : '',
      content: map['content'] is String ? map['content'] as String : '',
      category: _enumValue(SavedScanCategory.values, map['category'],
          SavedScanCategory.other),
      priority: rawPriority is num ? rawPriority.toInt() : 3,
      isFavorite: map['isFavorite'] is bool ? map['isFavorite'] as bool : false,
      status: _enumValue(SavedScanStatus.values, map['status'],
          SavedScanStatus.active),
      source: _enumValue(SavedScanSource.values, map['source'],
          SavedScanSource.typed),
      translatedText: map['translatedText'] is String
          ? map['translatedText'] as String : null,
      sourceLanguage: map['sourceLanguage'] is String
          ? map['sourceLanguage'] as String : null,
      targetLanguage: map['targetLanguage'] is String
          ? map['targetLanguage'] as String : null,
      createdAt: _dateValue(map['createdAt']),
      updatedAt: _dateValue(map['updatedAt']),
    );
  }

  static T _enumValue<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }

  static DateTime? _dateValue(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
