import 'app_view_model.dart';

import '../../backend/auth/auth.dart';

class ForgotPasswordViewModel extends AppViewModel {
  ForgotPasswordViewModel(this._authService);
  final AuthService _authService;
  bool isBusy = false;
  String? sentToEmail;
  String? errorMessage;

  Future<bool> sendResetLink(String email) async {
    if (isBusy) return false;
    isBusy = true;
    sentToEmail = null;
    errorMessage = null;
    notifyStateChanged();
    try {
      await _authService.sendPasswordResetEmail(email.trim());
      sentToEmail = email.trim();
      return true;
    } on AuthFailure catch (error) {
      errorMessage = error.message;
    } catch (_) {
      errorMessage = 'The reset email could not be sent. Please try again.';
    } finally {
      isBusy = false;
      notifyStateChanged();
    }
    return false;
  }
}
