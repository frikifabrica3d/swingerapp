import '../../domain/entities/profile_photo.dart';
import '../models/profile_photo_model.dart';

/// Mapper between ProfilePhotoModel (data) and ProfilePhoto (domain).
class ProfilePhotoMapper {
  const ProfilePhotoMapper._();

  /// Convert model to entity.
  static ProfilePhoto toEntity(ProfilePhotoModel model) {
    return ProfilePhoto(
      id: model.id,
      storagePath: model.storagePath,
      downloadUrl: model.downloadUrl,
      createdAt: model.createdAt,
      order: model.order,
      isPrimary: model.isPrimary,
      width: model.width,
      height: model.height,
    );
  }

  /// Convert entity to model.
  static ProfilePhotoModel toModel(ProfilePhoto entity) {
    return ProfilePhotoModel(
      id: entity.id,
      storagePath: entity.storagePath,
      downloadUrl: entity.downloadUrl,
      createdAt: entity.createdAt,
      order: entity.order,
      isPrimary: entity.isPrimary,
      width: entity.width,
      height: entity.height,
    );
  }

  /// Convert list of models to entities.
  static List<ProfilePhoto> toEntityList(List<ProfilePhotoModel> models) {
    return models.map(toEntity).toList();
  }

  /// Convert list of entities to models.
  static List<ProfilePhotoModel> toModelList(List<ProfilePhoto> entities) {
    return entities.map(toModel).toList();
  }
}
