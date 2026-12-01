/// Validation results are deliberately UI-agnostic. Presentation maps them
/// to localized messages.
enum ValidationError { requiredField, invalidEmail, tooLong, invalidPhone }

abstract final class Validators {
  static final RegExp _emailLocal = RegExp(
    r'^[A-Za-z0-9_+\-]+(?:\.[A-Za-z0-9_+\-]+)*$',
  );
  static final RegExp _emailLabel = RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9_-]*[A-Za-z0-9])?$',
  );
  static final RegExp _tld = RegExp(r'^[A-Za-z]{2,}$');
  static final RegExp _egyptianPhone = RegExp(r'^01[0125]\d{8}$');
  static final RegExp _egyptianInternationalPhone = RegExp(r'^1[0125]\d{8}$');

  static const Map<String, String> _invisibleCharacters = {
    '\u200B': '',
    '\u200C': '',
    '\u200D': '',
    '\u200E': '',
    '\u200F': '',
    '\u202A': '',
    '\u202B': '',
    '\u202C': '',
    '\u202D': '',
    '\u202E': '',
    '\u2066': '',
    '\u2067': '',
    '\u2068': '',
    '\u2069': '',
    '\uFEFF': '',
  };

  static String normalizeEmail(String value) {
    var normalized = value.trim().toLowerCase();
    for (final MapEntry<String, String> entry in _invisibleCharacters.entries) {
      normalized = normalized.replaceAll(entry.key, entry.value);
    }
    return normalized;
  }

  static ValidationError? validateEmail(String value) {
    final String normalized = normalizeEmail(value);
    if (normalized.isEmpty) return ValidationError.requiredField;
    if (normalized.length > 254) return ValidationError.tooLong;

    final List<String> parts = normalized.split('@');
    if (parts.length != 2) return ValidationError.invalidEmail;
    final String local = parts.first;
    final List<String> labels = parts.last.split('.');
    if (local.length > 64 ||
        local.contains(' ') ||
        !_emailLocal.hasMatch(local) ||
        labels.length < 2 ||
        labels.any((String label) => !_emailLabel.hasMatch(label)) ||
        !_tld.hasMatch(labels.last)) {
      return ValidationError.invalidEmail;
    }
    return null;
  }

  static ValidationError? validateRequired(String value) =>
      value.isEmpty ? ValidationError.requiredField : null;

  static String _normalizeDigits(String value) {
    final StringBuffer result = StringBuffer();
    for (final int codeUnit in value.runes) {
      if (codeUnit >= 0x0660 && codeUnit <= 0x0669) {
        result.writeCharCode(codeUnit - 0x0660 + 0x30);
      } else if (codeUnit >= 0x06F0 && codeUnit <= 0x06F9) {
        result.writeCharCode(codeUnit - 0x06F0 + 0x30);
      } else {
        result.writeCharCode(codeUnit);
      }
    }
    return result.toString();
  }

  static String? normalizeEgyptPhone(String value) {
    final String normalized = _normalizeDigits(value)
        .replaceAll(RegExp(r'[\s\-()]'), '')
        .trim();
    if (_egyptianPhone.hasMatch(normalized)) {
      return '+20${normalized.substring(1)}';
    }
    if (normalized.startsWith('+20')) {
      final String national = normalized.substring(3);
      if (_egyptianInternationalPhone.hasMatch(national)) return '+20$national';
    }
    if (normalized.startsWith('0020')) {
      final String national = normalized.substring(4);
      if (_egyptianInternationalPhone.hasMatch(national)) return '+20$national';
    }
    return null;
  }

  static ValidationError? validateEgyptPhone(String value) {
    if (value.trim().isEmpty) return ValidationError.requiredField;
    return normalizeEgyptPhone(value) == null
        ? ValidationError.invalidPhone
        : null;
  }
}
