import 'app_user.dart';

abstract interface class AuthService {
  AppUser? get currentUser;
  Stream<AppUser?> get userChanges;
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  });
  Future<void> signIn({required String email, required String password});
  Future<void> sendPasswordResetEmail(String email);
  Future<void> sendEmailVerification();
  Future<bool> reloadCurrentUser();
  Future<void> signOut();
}
