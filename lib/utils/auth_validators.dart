class AuthValidators {
  AuthValidators._();

  static final RegExp _emailPattern = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@"
    r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
    r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$',
  );

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? fullName(String? value) {
    return requiredField(value, 'Full name');
  }

  static String? email(String? value) {
    final requiredError = requiredField(value, 'Email');

    if (requiredError != null) {
      return requiredError;
    }

    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  static String? password(String? value, {bool enforceMinimum = true}) {
    final requiredError = requiredField(value, 'Password');

    if (requiredError != null) {
      return requiredError;
    }

    if (enforceMinimum && value!.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final requiredError = requiredField(value, 'Confirm password');

    if (requiredError != null) {
      return requiredError;
    }

    if (value != password) {
      return 'Passwords do not match.';
    }

    return null;
  }
}
