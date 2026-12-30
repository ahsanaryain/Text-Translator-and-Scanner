import 'package:flutter/foundation.dart';

abstract class AppViewModel extends ChangeNotifier {
  bool _isDisposed = false;

  void notifyStateChanged() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
