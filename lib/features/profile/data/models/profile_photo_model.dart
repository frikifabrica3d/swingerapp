import 'package:cloud_firestore/cloud_firestore.dart';

/// Data model for profile photo (Firestore document).
/// Maps to: users/{uid}/photos/{photoId}
class ProfilePhotoModel {
  const ProfilePhotoModel({
    required this.id,
    required this.storagePath,
    required this.downloadUrl,
    required this.createdAt,
    this.order = 0,
    this.isPrimary = false,
    this.width,
    this.height,
    this.metadata,
  });

  /// Document ID (also photo ID).
  final String id;

  /// Storage path.
  final String storagePath;

  /// Download URL.
  final String downloadUrl;

  /// Created timestamp.
  final DateTime createdAt;

  /// Order in grid.
  final int order;

  /// Primary photo flag.
  final bool isPrimary;

  /// Image width.
  final int? width;

  /// Image height.
  final int? height;

  /// Additional metadata.
  final Map<String, dynamic>? metadata;

  /// Create from Firestore document.
  factory ProfilePhotoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null');
    }

    return ProfilePhotoModel(
      id: doc.id,
      storagePath: data['storagePath'] as String? ?? '',
      downloadUrl: data['downloadUrl'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      order: (data['order'] as num?)?.toInt() ?? 0,
      isPrimary: data['isPrimary'] as bool? ?? false,
      width: (data['width'] as num?)?.toInt(),
      height: (data['height'] as num?)?.toInt(),
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert to Firestore document data.
  Map<String, dynamic> toFirestore() {
    return {
      'storagePath': storagePath,
      'downloadUrl': downloadUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'order': order,
      'isPrimary': isPrimary,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (metadata != null) 'metadata': metadata,
    };
  }

  /// Create a copy with updated fields.
  ProfilePhotoModel copyWith({
    String? id,
    String? storagePath,
    String? downloadUrl,
    DateTime? createdAt,
    int? order,
    bool? isPrimary,
    int? width,
    int? height,
    Map<String, dynamic>? metadata,
  }) {
    return ProfilePhotoModel(
      id: id ?? this.id,
      storagePath: storagePath ?? this.storagePath,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      createdAt: createdAt ?? this.createdAt,
      order: order ?? this.order,
      isPrimary: isPrimary ?? this.isPrimary,
      width: width ?? this.width,
      height: height ?? this.height,
      metadata: metadata ?? this.metadata,
    );
  }
}
