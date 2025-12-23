// =============================================================================
// DISCOVERY FIRESTORE DATASOURCE
// =============================================================================
// Data layer datasource for fetching discovery candidates from Firestore.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../models/discovery_filters_model.dart';
import '../models/discovery_profile_model.dart';

/// Result types for datasource operations
sealed class DiscoveryDatasourceResult<T> {
  const DiscoveryDatasourceResult();
}

class DatasourceSuccess<T> extends DiscoveryDatasourceResult<T> {
  const DatasourceSuccess(this.data, {this.hasMore = false, this.lastCursor});
  final T data;
  final bool hasMore;
  final String? lastCursor;
}

class DatasourceError<T> extends DiscoveryDatasourceResult<T> {
  const DatasourceError(this.message, {this.code});
  final String message;
  final String? code;
}

/// Firestore datasource for discovery operations.
class DiscoveryFirestoreDatasource {
  DiscoveryFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // ===========================================================================
  // CANDIDATES
  // ===========================================================================

  /// Fetch candidate profiles for discovery.
  ///
  /// [currentUserId] - Current user to exclude
  /// [swipedIds] - IDs already swiped (to exclude)
  /// [blockedIds] - IDs blocked (to exclude)
  /// [filters] - Optional filters
  /// [limit] - Max results
  /// [cursor] - Pagination cursor (last doc ID)
  Future<DiscoveryDatasourceResult<List<DiscoveryProfileModel>>> getCandidates({
    required String currentUserId,
    Set<String> swipedIds = const {},
    Set<String> blockedIds = const {},
    DiscoveryFiltersModel? filters,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      // Build query
      Query<Map<String, dynamic>> query = _firestore
          .collection(FirestorePaths.users)
          .where('isOnboardingComplete', isEqualTo: true)
          .where('isAdultVerified', isEqualTo: true);

      // Apply photo filter if enabled
      if (filters?.showWithPhotoOnly ?? true) {
        query = query.where('photoUrl', isNotEqualTo: '');
      }

      // Order and limit
      query = query
          .orderBy('photoUrl')
          .orderBy(FieldPath.documentId)
          .limit(limit + 1);

      // Apply cursor for pagination
      if (cursor != null) {
        final cursorDoc = await _firestore
            .collection(FirestorePaths.users)
            .doc(cursor)
            .get();
        if (cursorDoc.exists) {
          query = query.startAfterDocument(cursorDoc);
        }
      }

      // Execute query
      final snapshot = await query.get();

      // Filter out current user, swiped, and blocked
      final excludeIds = {currentUserId, ...swipedIds, ...blockedIds};

      final models = <DiscoveryProfileModel>[];
      String? lastDocId;

      for (final doc in snapshot.docs) {
        if (excludeIds.contains(doc.id)) continue;

        final model = DiscoveryProfileModel.fromFirestore(doc);

        // Apply age filter
        if (filters != null) {
          if (model.age < filters.minAge || model.age > filters.maxAge) {
            continue;
          }
        }

        // Validate profile
        if (!model.isValidForDiscovery) continue;

        models.add(model);
        lastDocId = doc.id;

        // Stop when we have enough
        if (models.length >= limit) break;
      }

      final hasMore = snapshot.docs.length > limit;

      return DatasourceSuccess(
        models,
        hasMore: hasMore,
        lastCursor: hasMore ? lastDocId : null,
      );
    } on FirebaseException catch (e) {
      return DatasourceError(
        e.message ?? 'Error al obtener candidatos',
        code: e.code,
      );
    } catch (e) {
      return DatasourceError('Error inesperado: $e');
    }
  }

  /// Get a single candidate by ID
  Future<DiscoveryDatasourceResult<DiscoveryProfileModel>> getCandidateById({
    required String candidateId,
  }) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.users)
          .doc(candidateId)
          .get();

      if (!doc.exists) {
        return const DatasourceError('Perfil no encontrado', code: 'not-found');
      }

      final model = DiscoveryProfileModel.fromFirestore(doc);

      if (!model.isValidForDiscovery) {
        return const DatasourceError(
          'Perfil no disponible',
          code: 'invalid-profile',
        );
      }

      return DatasourceSuccess(model);
    } on FirebaseException catch (e) {
      return DatasourceError(
        e.message ?? 'Error al obtener perfil',
        code: e.code,
      );
    } catch (e) {
      return DatasourceError('Error inesperado: $e');
    }
  }

  // ===========================================================================
  // FILTERS
  // ===========================================================================

  /// Get saved filters for user
  Future<DiscoveryFiltersModel> getFilters({required String userId}) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection('settings')
          .doc('discovery_filters')
          .get();

      if (!doc.exists) {
        return const DiscoveryFiltersModel();
      }

      return DiscoveryFiltersModel.fromFirestore(doc);
    } catch (e) {
      // Return defaults on error
      return const DiscoveryFiltersModel();
    }
  }

  /// Save filters for user
  Future<void> saveFilters({
    required String userId,
    required DiscoveryFiltersModel filters,
  }) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .collection('settings')
        .doc('discovery_filters')
        .set(filters.toFirestore());
  }
}
