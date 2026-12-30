class AuthValidators {
  AuthValidators._();

  static final RegExp _emailPattern = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@"
    r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
    r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$',
  );

  static String? requiredField(String? value, String label) {
    return value == null || value.trim().isEmpty ? '$label is required.' : null;
  }

  static String? fullName(String? value) => requiredField(value, 'Full name');

  static String? email(String? value) {
    final required = requiredField(value, 'Email');
    if (required != null) return required;
    return _emailPattern.hasMatch(value!.trim())
        ? null
        : 'Enter a valid email address.';
  }

  static String? password(String? value, {bool enforceMinimum = true}) {
    final required = requiredField(value, 'Password');
    if (required != null) return required;
    if (enforceMinimum && value!.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final required = requiredField(value, 'Confirm password');
    if (required != null) return required;
    return value == password ? null : 'Passwords do not match.';
  }
}
