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
