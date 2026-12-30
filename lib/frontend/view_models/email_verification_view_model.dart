import 'app_view_model.dart';

import '../../backend/auth/auth.dart';

class EmailVerificationViewModel extends AppViewModel {
  EmailVerificationViewModel(this._authService);
  final AuthService _authService;
  bool isChecking = false;
  bool isSending = false;
  bool isSigningOut = false;
  String? feedback;
  String? errorMessage;

  Future<void> checkVerification() async {
    if (isChecking || isSending || isSigningOut) return;
    isChecking = true;
    _clearMessages();
    notifyStateChanged();
    try {
      final verified = await _authService.reloadCurrentUser();
      feedback = verified
          ? 'Email verified. Opening your account…'
          : 'It is not verified yet. Open the email link, then try again.';
    } on AuthFailure catch (error) {
      errorMessage = error.message;
    } catch (_) {
      errorMessage = 'The account status could not be refreshed. Please try again.';
    } finally {
      isChecking = false;
      notifyStateChanged();
    }
  }

  Future<void> resendEmail() async {
    if (isChecking || isSending || isSigningOut) return;
    isSending = true;
    _clearMessages();
    notifyStateChanged();
    try {
      await _authService.sendEmailVerification();
      feedback = 'Verification email sent. Check your inbox and spam folder.';
    } on AuthFailure catch (error) {
      errorMessage = error.message;
    } catch (_) {
      errorMessage = 'The verification email could not be sent. Please try again.';
    } finally {
      isSending = false;
      notifyStateChanged();
    }
  }

  Future<void> signOut() async {
    if (isChecking || isSending || isSigningOut) return;
    isSigningOut = true;
    _clearMessages();
    notifyStateChanged();
    try {
      await _authService.signOut();
    } on AuthFailure catch (error) {
      errorMessage = error.message;
    } catch (_) {
      errorMessage = 'Logout failed. Please try again.';
    } finally {
      isSigningOut = false;
      notifyStateChanged();
    }
  }

  void _clearMessages() {
    feedback = null;
    errorMessage = null;
  }
}
