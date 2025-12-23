import 'package:flutter/foundation.dart';

/// Profile photo entity for the grid.
/// Domain layer - pure Dart, no Firebase dependencies.
@immutable
class ProfilePhoto {
  const ProfilePhoto({
    required this.id,
    required this.storagePath,
    required this.downloadUrl,
    required this.createdAt,
    this.order = 0,
    this.isPrimary = false,
    this.width,
    this.height,
  });

  /// Unique identifier for the photo (also used as Firestore doc ID).
  final String id;

  /// Storage path (relative to bucket).
  /// Example: "users/abc123/photos/photo_1703278400000.jpg"
  final String storagePath;

  /// Download URL for displaying the image.
  final String downloadUrl;

  /// When the photo was uploaded.
  final DateTime createdAt;

  /// Order in the grid (0 = first).
  final int order;

  /// Whether this is the primary/featured photo.
  final bool isPrimary;

  /// Image width in pixels (optional).
  final int? width;

  /// Image height in pixels (optional).
  final int? height;

  /// Create a copy with updated fields.
  ProfilePhoto copyWith({
    String? id,
    String? storagePath,
    String? downloadUrl,
    DateTime? createdAt,
    int? order,
    bool? isPrimary,
    int? width,
    int? height,
  }) {
    return ProfilePhoto(
      id: id ?? this.id,
      storagePath: storagePath ?? this.storagePath,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      createdAt: createdAt ?? this.createdAt,
      order: order ?? this.order,
      isPrimary: isPrimary ?? this.isPrimary,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProfilePhoto && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'ProfilePhoto(id: $id, order: $order, isPrimary: $isPrimary)';
}

/// Result of listing photos.
@immutable
class ProfilePhotosResult {
  const ProfilePhotosResult({required this.photos, this.totalCount});

  /// List of photos.
  final List<ProfilePhoto> photos;

  /// Total count (if paginated).
  final int? totalCount;

  /// Whether there are photos.
  bool get isEmpty => photos.isEmpty;

  /// Whether there are photos.
  bool get isNotEmpty => photos.isNotEmpty;

  /// Get sorted photos by order.
  List<ProfilePhoto> get sortedByOrder =>
      [...photos]..sort((a, b) => a.order.compareTo(b.order));

  /// Get the primary photo (if any).
  ProfilePhoto? get primaryPhoto =>
      photos.where((p) => p.isPrimary).firstOrNull;
}
