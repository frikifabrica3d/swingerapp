/// Application-wide constants.
/// Centralized limits, sizes, and configuration values.
abstract class AppConstants {
  AppConstants._();

  // ============ App Info ============

  /// Application name
  static const String appName = 'SwingerApp';

  /// Application version (update on release)
  static const String appVersion = '1.0.0';

  // ============ Validation Limits ============

  /// Minimum password length
  static const int minPasswordLength = 8;

  /// Maximum password length
  static const int maxPasswordLength = 128;

  /// Minimum username length
  static const int minUsernameLength = 3;

  /// Maximum username length
  static const int maxUsernameLength = 20;

  /// Minimum full name length
  static const int minFullNameLength = 2;

  /// Maximum full name length
  static const int maxFullNameLength = 50;

  /// Maximum bio length
  static const int maxBioLength = 500;

  /// Minimum age to register (in years)
  static const int minAge = 18;

  /// Maximum interests selectable
  static const int maxInterests = 10;

  // ============ Media Limits ============

  /// Maximum image file size (5 MB)
  static const int maxImageSizeBytes = 5 * 1024 * 1024;

  /// Maximum video file size (50 MB)
  static const int maxVideoSizeBytes = 50 * 1024 * 1024;

  /// Maximum profile photos
  static const int maxProfilePhotos = 6;

  /// Avatar image quality (0-100)
  static const int avatarImageQuality = 85;

  /// Profile photo quality (0-100)
  static const int profilePhotoQuality = 90;

  /// Max image dimension for resize
  static const int maxImageDimension = 1080;

  // ============ Pagination ============

  /// Default page size for lists
  static const int defaultPageSize = 20;

  /// Feed page size
  static const int feedPageSize = 15;

  /// Chat messages page size
  static const int chatPageSize = 50;

  /// Discovery deck size
  static const int discoveryDeckSize = 10;

  // ============ Timeouts ============

  /// Network request timeout (seconds)
  static const int networkTimeoutSeconds = 30;

  /// Cache duration (hours)
  static const int cacheDurationHours = 24;

  // ============ Feature Flags ============

  /// Enable premium features (future)
  static const bool enablePremium = false;

  /// Enable reels feature
  static const bool enableReels = false;

  /// Enable stories feature
  static const bool enableStories = false;

  // ============ UI Constants ============

  /// Default border radius
  static const double defaultBorderRadius = 12.0;

  /// Default padding
  static const double defaultPadding = 16.0;

  /// Default card elevation
  static const double defaultCardElevation = 2.0;

  /// Avatar size small
  static const double avatarSizeSmall = 32.0;

  /// Avatar size medium
  static const double avatarSizeMedium = 48.0;

  /// Avatar size large
  static const double avatarSizeLarge = 80.0;

  /// Bottom nav height
  static const double bottomNavHeight = 64.0;
}
