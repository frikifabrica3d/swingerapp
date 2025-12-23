/// Firebase Storage paths.
/// Centralized path definitions for consistency.
///
/// IMPORTANTE: Estos paths deben coincidir exactamente con los definidos
/// en storage.rules para que las reglas de seguridad funcionen.
class StoragePaths {
  StoragePaths._();

  // ============ Constraints ============

  /// Maximum file size in bytes (5MB)
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  /// Maximum file size in MB (for display)
  static const int maxFileSizeMB = 5;

  /// Allowed image content types
  static const List<String> allowedImageTypes = [
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/heic',
    'image/heif',
  ];

  /// Default content type for uploads
  static const String defaultImageContentType = 'image/jpeg';

  // ============ Base Paths ============

  /// Base path for user files
  static String _userBase(String uid) => 'users/$uid';

  // ============ Avatar Paths ============

  /// Avatar file path (profile picture)
  /// Example: users/abc123/profile/avatar.jpg
  static String avatarPath(String uid) =>
      '${_userBase(uid)}/profile/avatar.jpg';

  /// Avatar folder path
  static String avatarFolder(String uid) => '${_userBase(uid)}/profile';

  // ============ Profile Photos Paths ============

  /// Profile photo path (for grid)
  /// Example: users/abc123/photos/photo_1703278400000.jpg
  static String photoPath(String uid, String photoId) =>
      '${_userBase(uid)}/photos/$photoId.jpg';

  /// Generate unique photo ID based on timestamp
  static String generatePhotoId() =>
      'photo_${DateTime.now().millisecondsSinceEpoch}';

  /// Photos folder path
  static String photosFolder(String uid) => '${_userBase(uid)}/photos';

  // ============ Private Files Paths ============

  /// Private file path (only owner access)
  static String privatePath(String uid, String filename) =>
      '${_userBase(uid)}/private/$filename';

  // ============ Post Paths ============

  /// Post media folder
  static String postMediaFolder(String postId) => 'posts/$postId';

  /// Post media file path
  static String postMediaPath(String postId, String mediaId) =>
      'posts/$postId/$mediaId.jpg';

  /// Generate unique media ID
  static String generateMediaId() =>
      'media_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}';

  // ============ Stories Paths ============

  /// Story media folder
  static String storyMediaFolder(String uid) => 'users/$uid/stories';

  /// Story media file path
  static String storyMediaPath(String uid, String storyId) =>
      'users/$uid/stories/$storyId.jpg';

  /// Generate unique story ID
  static String generateStoryId() =>
      'story_${DateTime.now().millisecondsSinceEpoch}';

  // ============ Validation Helpers ============

  /// Check if file size is within limits
  static bool isFileSizeValid(int sizeBytes) => sizeBytes <= maxFileSizeBytes;

  /// Check if content type is allowed
  static bool isContentTypeValid(String? contentType) {
    if (contentType == null) return false;
    return allowedImageTypes.any(
      (type) => contentType.startsWith(type.split('/')[0]),
    );
  }

  /// Get content type from file extension
  static String getContentTypeFromExtension(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      case 'heif':
        return 'image/heif';
      default:
        return defaultImageContentType;
    }
  }

  /// Get human-readable error for file size
  static String fileSizeError(int actualSize) {
    final actualMB = (actualSize / (1024 * 1024)).toStringAsFixed(1);
    return 'Archivo demasiado grande ($actualMB MB). Máximo: $maxFileSizeMB MB';
  }

  /// Get human-readable error for content type
  static String contentTypeError(String? contentType) {
    return 'Formato no permitido: ${contentType ?? "desconocido"}. '
        'Usa JPG, PNG o WebP.';
  }
}
