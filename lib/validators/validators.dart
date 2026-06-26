/// Reusable validators that return `null` when valid, otherwise an error message.
///
/// Keeping validation here keeps UI widgets thin and makes validation logic
/// trivial to unit test independently.
class Validators {
  Validators._();

  /// Validates that a field is not empty.
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates a name (letters, spaces, hyphens, apostrophes only).
  static String? name(String? value, {String fieldName = 'Name'}) {
    final emptyCheck = required(value, fieldName: fieldName);
    if (emptyCheck != null) return emptyCheck;

    final trimmed = value!.trim();
    if (trimmed.length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    final nameRegex = RegExp(r"^[a-zA-Z][a-zA-Z\s'\-]*$");
    if (!nameRegex.hasMatch(trimmed)) {
      return '$fieldName can only contain letters';
    }
    return null;
  }

  /// Validates email format with a sensible regex.
  static String? email(String? value) {
    final emptyCheck = required(value, fieldName: 'Email');
    if (emptyCheck != null) return emptyCheck;

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validates password rules:
  /// - At least 6 characters
  /// - At least 1 uppercase letter
  /// - At least 1 special character
  static String? password(String? value) {
    final emptyCheck = required(value, fieldName: 'Password');
    if (emptyCheck != null) return emptyCheck;

    if (value!.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Add at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\/;`~]'))) {
      return 'Add at least one special character';
    }
    return null;
  }

  /// Validates that confirm password matches the original.
  static String? confirmPassword(String? value, String original) {
    final emptyCheck = required(value, fieldName: 'Confirm password');
    if (emptyCheck != null) return emptyCheck;
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validates a course title (min 3 characters).
  static String? courseTitle(String? value) {
    final emptyCheck = required(value, fieldName: 'Title');
    if (emptyCheck != null) return emptyCheck;
    if (value!.trim().length < 3) {
      return 'Title must be at least 3 characters';
    }
    return null;
  }

  /// Validates a course description (min 10 characters).
  static String? courseDescription(String? value) {
    final emptyCheck = required(value, fieldName: 'Description');
    if (emptyCheck != null) return emptyCheck;
    if (value!.trim().length < 10) {
      return 'Description must be at least 10 characters';
    }
    return null;
  }

  /// Granular password rule checks (used to render the live checklist UI).
  static bool hasMinLength(String value) => value.length >= 6;
  static bool hasUppercase(String value) => value.contains(RegExp(r'[A-Z]'));
  static bool hasSpecialChar(String value) =>
      value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\/;`~]'));
}
