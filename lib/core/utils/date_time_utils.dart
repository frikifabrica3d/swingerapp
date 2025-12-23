/// Date and time utility functions.
/// Pure Dart - no Flutter dependencies.
class DateTimeUtils {
  DateTimeUtils._();

  /// Calculates age from birth date.
  static int calculateAge(DateTime birthDate, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    int age = now.year - birthDate.year;

    // Adjust if birthday hasn't occurred this year
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  /// Checks if person is an adult (18+).
  static bool isAdult(DateTime birthDate, [DateTime? referenceDate]) {
    return calculateAge(birthDate, referenceDate) >= 18;
  }

  /// Checks if person is a minor (<18).
  static bool isMinor(DateTime birthDate, [DateTime? referenceDate]) {
    return !isAdult(birthDate, referenceDate);
  }

  /// Formats date as readable string (e.g., "December 22, 2025").
  static String formatDate(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// Formats date as short string (e.g., "22/12/2025").
  static String formatDateShort(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  /// Gets minimum allowed birth date (120 years ago).
  static DateTime get minBirthDate {
    final now = DateTime.now();
    return DateTime(now.year - 120, now.month, now.day);
  }

  /// Gets maximum allowed birth date (18 years ago).
  static DateTime get maxBirthDateForAdult {
    final now = DateTime.now();
    return DateTime(now.year - 18, now.month, now.day);
  }

  /// Gets initial date for DOB picker (25 years ago as reasonable default).
  static DateTime get defaultBirthDate {
    final now = DateTime.now();
    return DateTime(now.year - 25, now.month, now.day);
  }

  /// Returns a human-readable "time ago" string (e.g., "hace 5 min", "hace 2 horas").
  static String timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'ahora';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return 'hace ${minutes}m';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'hace ${hours}h';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return 'hace ${days}d';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return 'hace ${weeks}sem';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'hace ${months}mes';
    } else {
      final years = (difference.inDays / 365).floor();
      return 'hace ${years}a';
    }
  }
}
