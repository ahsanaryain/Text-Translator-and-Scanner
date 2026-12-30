import 'app_view_model.dart';
import 'package:flutter/services.dart';

class ScannedTextViewModel extends AppViewModel {
  ScannedTextViewModel(String initialText) : text = initialText.trim();

  String text;
  bool get hasText => text.trim().isNotEmpty;

  void updateText(String value) {
    text = value;
    notifyStateChanged();
  }

  Future<bool> copyText() async {
    if (!hasText) return false;
    await Clipboard.setData(ClipboardData(text: text.trim()));
    return true;
  }
}
