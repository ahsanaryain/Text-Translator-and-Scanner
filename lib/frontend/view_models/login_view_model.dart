import 'app_view_model.dart';

import '../../backend/auth/auth.dart';

class LoginViewModel extends AppViewModel {
  LoginViewModel(this._authService);
  final AuthService _authService;
  bool isBusy = false;
  String? errorMessage;

  Future<bool> signIn(String email, String password) async {
    if (isBusy) return false;
    isBusy = true;
    errorMessage = null;
    notifyStateChanged();
    try {
      await _authService.signIn(email: email, password: password);
      return true;
    } on AuthFailure catch (error) {
      errorMessage = error.message;
    } catch (_) {
      errorMessage = 'Login failed. Please try again.';
    } finally {
      isBusy = false;
      notifyStateChanged();
    }
    return false;
  }
}
