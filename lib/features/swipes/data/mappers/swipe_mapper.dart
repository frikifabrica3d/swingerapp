// =============================================================================
// SWIPE MAPPER
// =============================================================================
// Maps between data models and domain entities.
// =============================================================================

import '../../domain/entities/swipe.dart';
import '../models/swipe_model.dart';

/// Mapper for swipe-related conversions.
class SwipeMapper {
  SwipeMapper._();

  // ===========================================================================
  // MODEL TO ENTITY
  // ===========================================================================

  /// Convert model to domain entity
  static Swipe toEntity(SwipeModel model) {
    return Swipe(
      fromUid: model.fromUid,
      toUid: model.toUid,
      direction: model.directionEnum,
      createdAt: model.createdAt,
      source: model.sourceEnum,
      metadata: model.metadata,
    );
  }

  /// Convert list of models to entities
  static List<Swipe> toEntities(List<SwipeModel> models) {
    return models.map(toEntity).toList();
  }

  // ===========================================================================
  // ENTITY TO MODEL
  // ===========================================================================

  /// Convert domain entity to model for storage
  static SwipeModel toModel(Swipe entity) {
    return SwipeModel(
      fromUid: entity.fromUid,
      toUid: entity.toUid,
      direction: entity.direction.value,
      createdAt: entity.createdAt,
      source: entity.source.value,
      metadata: entity.metadata,
    );
  }

  // ===========================================================================
  // RESULT MAPPING
  // ===========================================================================

  /// Create SwipeSuccess from model
  static SwipeSuccess toSuccess(
    SwipeModel model, {
    bool isMatch = false,
    String? matchId,
  }) {
    return SwipeSuccess(
      swipe: toEntity(model),
      isMatch: isMatch,
      matchId: matchId,
    );
  }

  /// Create SwipeFailure from exception
  static SwipeFailure toFailure(Object error) {
    if (error is Exception) {
      return SwipeFailure(error.toString(), code: 'unknown');
    }
    return SwipeFailure('Error desconocido', code: 'unknown');
  }

  /// Map Firebase error codes to user-friendly messages
  static SwipeFailure mapFirebaseError(String code, String? message) {
    switch (code) {
      case 'permission-denied':
        return const SwipeFailure(
          'No tienes permiso para esta acción',
          code: 'permission-denied',
        );
      case 'unauthenticated':
        return const SwipeFailure(
          'Sesión expirada. Inicia sesión de nuevo',
          code: 'unauthenticated',
        );
      case 'not-found':
        return const SwipeFailure('Perfil no encontrado', code: 'not-found');
      case 'unavailable':
        return const SwipeFailure(
          'Servicio no disponible. Intenta más tarde',
          code: 'unavailable',
        );
      default:
        return SwipeFailure(message ?? 'Error al procesar swipe', code: code);
    }
  }
}
