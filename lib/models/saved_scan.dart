import 'package:cloud_firestore/cloud_firestore.dart';

enum SavedScanCategory { study, work, personal, other }

enum SavedScanSource { camera, gallery, typed }

enum SavedScanStatus { active, archived }

extension SavedScanCategoryLabel on SavedScanCategory {
  String get label => switch (this) {
    SavedScanCategory.study => 'Study',
    SavedScanCategory.work => 'Work',
    SavedScanCategory.personal => 'Personal',
    SavedScanCategory.other => 'Other',
  };
}

extension SavedScanSourceLabel on SavedScanSource {
  String get label => switch (this) {
    SavedScanSource.camera => 'Camera',
    SavedScanSource.gallery => 'Gallery',
    SavedScanSource.typed => 'Typed text',
  };
}

extension SavedScanStatusLabel on SavedScanStatus {
  String get label => switch (this) {
    SavedScanStatus.active => 'Active',
    SavedScanStatus.archived => 'Archived',
  };
}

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

  /// Original scanned or typed text.
  final String content;

  final SavedScanCategory category;
  final int priority;
  final bool isFavorite;
  final SavedScanStatus status;
  final SavedScanSource source;

  /// Translation fields are optional to keep older saved-scan documents valid.
  final String? translatedText;
  final String? sourceLanguage;
  final String? targetLanguage;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get normalizedTitle => normalizeTitle(title);

  bool get hasTranslation =>
      translatedText?.trim().isNotEmpty == true &&
      sourceLanguage?.trim().isNotEmpty == true &&
      targetLanguage?.trim().isNotEmpty == true;

  bool get hasAnyTranslationData =>
      translatedText != null ||
      sourceLanguage != null ||
      targetLanguage != null;

  int get wordCount {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return 0;
    }

    return trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
  }

  static String normalizeTitle(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Firestore-ready fields. New records receive server timestamps; the
  /// repository removes `createdAt` from updates to preserve the original.
  Map<String, dynamic> toMap() {
    if (hasAnyTranslationData && !hasTranslation) {
      throw StateError(
        'Translation text, source language, and target language '
        'must all be provided together.',
      );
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
  }) {
    return SavedScan(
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
  }

  factory SavedScan.fromMap(String id, Map<String, dynamic> map) {
    final rawPriority = map['priority'];

    return SavedScan(
      id: id,
      title: map['title'] is String ? map['title'] as String : '',
      content: map['content'] is String ? map['content'] as String : '',
      category: _enumFromName(
        SavedScanCategory.values,
        map['category'],
        SavedScanCategory.other,
      ),
      priority: rawPriority is num ? rawPriority.toInt() : 3,
      isFavorite: map['isFavorite'] is bool ? map['isFavorite'] as bool : false,
      status: _enumFromName(
        SavedScanStatus.values,
        map['status'],
        SavedScanStatus.active,
      ),
      source: _enumFromName(
        SavedScanSource.values,
        map['source'],
        SavedScanSource.typed,
      ),
      translatedText: map['translatedText'] is String
          ? map['translatedText'] as String
          : null,
      sourceLanguage: map['sourceLanguage'] is String
          ? map['sourceLanguage'] as String
          : null,
      targetLanguage: map['targetLanguage'] is String
          ? map['targetLanguage'] as String
          : null,
      createdAt: _dateFrom(map['createdAt']),
      updatedAt: _dateFrom(map['updatedAt']),
    );
  }

  static T _enumFromName<T extends Enum>(
    List<T> values,
    Object? name,
    T fallback,
  ) {
    for (final value in values) {
      if (value.name == name) {
        return value;
      }
    }

    return fallback;
  }

  static DateTime? _dateFrom(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}
