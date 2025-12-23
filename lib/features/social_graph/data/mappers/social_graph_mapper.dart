import '../../domain/entities/follow_edge.dart';
import '../models/follow_edge_model.dart';

/// Mapper for converting between FollowEdge entities and models.
class SocialGraphMapper {
  /// Convert model to entity
  static FollowEdge toEntity(FollowEdgeModel model) {
    return model.toEntity();
  }

  /// Convert entity to model
  static FollowEdgeModel toModel(FollowEdge entity) {
    return FollowEdgeModel.fromEntity(entity);
  }

  /// Convert list of models to entities
  static List<FollowEdge> toEntityList(List<FollowEdgeModel> models) {
    return models.map((model) => model.toEntity()).toList();
  }

  /// Convert list of entities to models
  static List<FollowEdgeModel> toModelList(List<FollowEdge> entities) {
    return entities.map((entity) => FollowEdgeModel.fromEntity(entity)).toList();
  }
}
