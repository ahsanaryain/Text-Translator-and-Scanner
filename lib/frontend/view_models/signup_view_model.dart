import 'app_view_model.dart';

import '../../backend/auth/auth.dart';

class SignupViewModel extends AppViewModel {
  SignupViewModel(this._authService);
  final AuthService _authService;
  bool isBusy = false;
  String? errorMessage;

  Future<bool> createAccount(String name, String email, String password) async {
    if (isBusy) return false;
    isBusy = true;
    errorMessage = null;
    notifyStateChanged();
    try {
      await _authService.signUp(
        fullName: name,
        email: email,
        password: password,
      );
      return true;
    } on AuthFailure catch (error) {
      errorMessage = error.message;
    } catch (_) {
      errorMessage = 'The account could not be created. Please try again.';
    } finally {
      isBusy = false;
      notifyStateChanged();
    }
    return false;
  }
}
