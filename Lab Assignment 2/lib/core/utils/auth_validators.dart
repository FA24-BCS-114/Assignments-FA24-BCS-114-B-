/// Structured evaluation of password security rules.
class PasswordStrengthResult {
  const PasswordStrengthResult({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasDigit,
    required this.hasSpecialChar,
  });

  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasDigit;
  final bool hasSpecialChar;

  /// Score between 0 and 4 representing satisfied security criteria.
  int get score {
    var count = 0;
    if (hasMinLength) count++;
    if (hasUppercase) count++;
    if (hasDigit) count++;
    if (hasSpecialChar) count++;
    return count;
  }

  /// True when all 4 private-banking password rules are met.
  bool get isStrong => score == 4;

  String get label {
    switch (score) {
      case 0:
        return 'Enter password';
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Strong';
      case 4:
        return 'Vault-Grade';
      default:
        return 'Weak';
    }
  }
}

/// Centralized input validation logic for authentication & profile forms.
class AuthValidators {
  AuthValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9.!#$%&*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$',
  );
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _specialCharRegex =
      RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\\[\]~`;]');
  static final RegExp _phoneRegex = RegExp(r'^[+0-9\s\-()]{7,20}$');

  static String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address (e.g. name@domain.com).';
    }
    return null;
  }

  static PasswordStrengthResult evaluatePasswordStrength(String password) {
    return PasswordStrengthResult(
      hasMinLength: password.length >= 8,
      hasUppercase: _uppercaseRegex.hasMatch(password),
      hasDigit: _digitRegex.hasMatch(password),
      hasSpecialChar: _specialCharRegex.hasMatch(password),
    );
  }

  /// Strict validation used during account registration.
  static String? validateRegistrationPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    final result = evaluatePasswordStrength(password);
    if (!result.hasMinLength) {
      return 'Password must be at least 8 characters long.';
    }
    if (!result.hasUppercase) {
      return 'Include at least one uppercase letter (A-Z).';
    }
    if (!result.hasDigit) {
      return 'Include at least one number (0-9).';
    }
    if (!result.hasSpecialChar) {
      return 'Include at least one special character (e.g. !@#\$%).';
    }
    return null;
  }

  /// Validation used during sign-in (does not reject legacy password formats).
  static String? validateLoginPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Please confirm your password.';
    }
    if (confirm != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? validateFullName(String? value, {bool required = false}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return required ? 'Full name is required.' : null;
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (trimmed.length > 60) {
      return 'Name must be 60 characters or fewer.';
    }
    return null;
  }

  static String? validateDisplayTitle(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length > 50) {
      return 'Title must be 50 characters or fewer.';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return null;
    if (!_phoneRegex.hasMatch(trimmed)) {
      return 'Enter a valid phone number (7-20 digits).';
    }
    return null;
  }
}
