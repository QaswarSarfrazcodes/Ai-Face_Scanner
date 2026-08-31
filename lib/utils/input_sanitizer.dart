/// Centralized input validation and sanitization.
/// Protects against malformed emails, leading/trailing whitespace corruption,
/// control characters, HTML tags, and ensures consistent password rules across the app.
class InputSanitizer {
  InputSanitizer._();

  static final _emailRegex =
      RegExp(r'^[\w\.\+\-]+@[a-zA-Z0-9\-]+(\.[a-zA-Z0-9\-]+)+$');
  static final _tagRegex = RegExp(r'[<>"' "'" r'\x00-\x1F\x7F]');

  /// Normalize an email: lowercased, trimmed.
  static String sanitizeEmail(String email) => email.trim().toLowerCase();

  /// Validate an email format.
  static bool isValidEmail(String email) {
    final sanitized = sanitizeEmail(email);
    if (sanitized.isEmpty || sanitized.length > 254) return false;
    return _emailRegex.hasMatch(sanitized);
  }

  /// Strip HTML tags and control characters, trim and clamp length.
  static String sanitizeName(String name, {int maxLength = 80}) {
    final cleaned = name.replaceAll(_tagRegex, '').trim();
    return cleaned.length > maxLength ? cleaned.substring(0, maxLength) : cleaned;
  }

  /// Validates password length and returns an error message if invalid.
  static String? validatePassword(String password, {int minLength = 6}) {
    if (password.isEmpty) {
      return 'Password cannot be empty';
    }
    if (password.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }
}
