/// Validation utilities for form fields.
/// Pure Dart - no Flutter dependencies.
class Validators {
  Validators._();

  /// Email regex pattern
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Username regex: only letters, numbers, underscore
  static final _usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');

  /// Validates email format.
  /// Returns error message or null if valid.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// Validates password.
  /// Returns error message or null if valid.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Validates confirm password matches password.
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validates full name.
  /// Returns error message or null if valid.
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 3) {
      return 'Full name must be at least 3 characters';
    }
    if (value.trim().length > 100) {
      return 'Full name is too long';
    }
    return null;
  }

  /// Validates username.
  /// Returns error message or null if valid.
  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }

    final username = value.trim().toLowerCase();

    if (username.length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (username.length > 20) {
      return 'Username must be at most 20 characters';
    }
    if (username.contains(' ')) {
      return 'Username cannot contain spaces';
    }
    if (!_usernameRegex.hasMatch(username)) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    if (username.startsWith('_') || username.endsWith('_')) {
      return 'Username cannot start or end with underscore';
    }

    return null;
  }

  /// Normalizes username to lowercase.
  static String normalizeUsername(String username) {
    return username.trim().toLowerCase();
  }

  /// Validates birth date (must be 18+).
  /// Returns error message or null if valid.
  static String? validateBirthDate(DateTime? value) {
    if (value == null) {
      return 'Date of birth is required';
    }

    final now = DateTime.now();
    final age = _calculateAge(value, now);

    if (age < 18) {
      return 'You must be at least 18 years old to register';
    }
    if (age > 120) {
      return 'Please enter a valid date of birth';
    }

    return null;
  }

  /// Calculates age from birth date.
  static int _calculateAge(DateTime birthDate, DateTime now) {
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// Validates bio (optional field).
  /// Returns error message or null if valid.
  static String? validateBio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Bio is optional
    }
    if (value.trim().length > 500) {
      return 'Bio must be at most 500 characters';
    }
    return null;
  }
}
