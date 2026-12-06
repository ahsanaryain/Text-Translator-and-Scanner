class SavedScanValidators {
  const SavedScanValidators._();

  static String? title(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) {
      return 'Title is required.';
    }
    if (title.length < 2) {
      return 'Title must be at least 2 characters.';
    }
    if (title.length > 50) {
      return 'Title must be 50 characters or fewer.';
    }
    return null;
  }

  static String? content(String? value) {
    final content = value?.trim() ?? '';
    if (content.isEmpty) {
      return 'Scanned text is required.';
    }
    if (content.length < 3) {
      return 'Scanned text must be at least 3 characters.';
    }
    if (content.length > 5000) {
      return 'Scanned text must be 5000 characters or fewer.';
    }
    return null;
  }

  static String? priority(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Priority is required.';
    }
    if (!RegExp(r'^\d+$').hasMatch(text)) {
      return 'Priority must contain numbers only.';
    }

    final number = int.tryParse(text);
    if (number == null || number < 1 || number > 5) {
      return 'Priority must be between 1 and 5.';
    }
    return null;
  }
}
