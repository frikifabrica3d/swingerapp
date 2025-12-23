// =============================================================================
// DISCOVERY CANDIDATES PROVIDER
// =============================================================================
// Riverpod providers for discovery feature.
// Wires up repositories, datasources, and controllers.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../moderation/data/datasources/moderation_firestore_datasource.dart';
import '../../data/datasources/discovery_firestore_datasource.dart';
import '../../data/repositories/discovery_repository_impl.dart';
import '../../domain/repositories/discovery_repository.dart';
import '../../../swipes/data/datasources/swipes_firestore_datasource.dart';
import '../../../swipes/data/repositories/swipes_repository_impl.dart';
import '../../../swipes/domain/repositories/swipes_repository.dart';
import 'discovery_controller.dart';

// ===========================================================================
// DATASOURCE PROVIDERS
// ===========================================================================

/// Discovery Firestore datasource provider
final discoveryFirestoreDatasourceProvider =
    Provider<DiscoveryFirestoreDatasource>((ref) {
      return DiscoveryFirestoreDatasource(
        firestore: FirebaseFirestore.instance,
      );
    });

/// Swipes Firestore datasource provider
final swipesFirestoreDatasourceProvider = Provider<SwipesFirestoreDatasource>((
  ref,
) {
  return SwipesFirestoreDatasource(firestore: FirebaseFirestore.instance);
});

/// Moderation Firestore datasource provider
final moderationFirestoreDatasourceProvider =
    Provider<ModerationFirestoreDatasource>((ref) {
      return ModerationFirestoreDatasource(
        firestore: FirebaseFirestore.instance,
      );
    });

// ===========================================================================
// SWIPED IDS PROVIDER (for exclusion)
// ===========================================================================

/// Provider that gives swiped IDs for discovery exclusion
final swipedIdsProviderProvider = Provider<SwipedIdsProvider>((ref) {
  final datasource = ref.watch(swipesFirestoreDatasourceProvider);
  return _SwipedIdsProviderImpl(datasource);
});

class _SwipedIdsProviderImpl implements SwipedIdsProvider {
  _SwipedIdsProviderImpl(this._datasource);
  final SwipesFirestoreDatasource _datasource;

  @override
  Future<Set<String>> getSwipedIds(String userId) {
    return _datasource.getSwipedIds(userId: userId);
  }
}

/// Provider that gives blocked IDs for discovery exclusion
final blockedIdsProviderProvider = Provider<BlockedIdsProvider>((ref) {
  final datasource = ref.watch(moderationFirestoreDatasourceProvider);
  return _BlockedIdsProviderImpl(datasource);
});

class _BlockedIdsProviderImpl implements BlockedIdsProvider {
  _BlockedIdsProviderImpl(this._datasource);
  final ModerationFirestoreDatasource _datasource;

  @override
  Future<Set<String>> getBlockedIds(String userId) async {
    // Get users we blocked (we cannot query users who blocked us due to security rules)
    final blockedByMe = await _datasource.getBlockedIds(userId: userId);
    return blockedByMe;
  }
}

// ===========================================================================
// REPOSITORY PROVIDERS
// ===========================================================================

/// Discovery repository provider
final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) {
  return DiscoveryRepositoryImpl(
    firestoreDatasource: ref.watch(discoveryFirestoreDatasourceProvider),
    swipedIdsProvider: ref.watch(swipedIdsProviderProvider),
    blockedIdsProvider: ref.watch(blockedIdsProviderProvider),
  );
});

/// Swipes repository provider
final swipesRepositoryProvider = Provider<SwipesRepository>((ref) {
  return SwipesRepositoryImpl(
    firestoreDatasource: ref.watch(swipesFirestoreDatasourceProvider),
  );
});

// ===========================================================================
// CONTROLLER PROVIDER
// ===========================================================================

/// Discovery controller provider (StateNotifier)
final discoveryControllerProvider =
    StateNotifierProvider<DiscoveryController, DiscoveryState>((ref) {
      final controller = DiscoveryController(
        discoveryRepository: ref.watch(discoveryRepositoryProvider),
        swipesRepository: ref.watch(swipesRepositoryProvider),
      );

      // Auto-initialize when user changes
      ref.listen(currentUserProvider, (previous, next) {
        if (next != null) {
          controller.initialize(next.uid);
        }
      });

      // Initialize if already authenticated
      final currentUser = ref.read(currentUserProvider);
      if (currentUser != null) {
        Future.microtask(() => controller.initialize(currentUser.uid));
      }

      return controller;
    });

// ===========================================================================
// CONVENIENCE PROVIDERS
// ===========================================================================

/// Current discovery state
final discoveryStateProvider = Provider<DiscoveryState>((ref) {
  return ref.watch(discoveryControllerProvider);
});

/// Whether discovery is loading
final isDiscoveryLoadingProvider = Provider<bool>((ref) {
  final state = ref.watch(discoveryControllerProvider);
  return state is DiscoveryLoading;
});

/// Whether discovery deck is empty
final isDiscoveryEmptyProvider = Provider<bool>((ref) {
  final state = ref.watch(discoveryControllerProvider);
  return state is DiscoveryEmpty || (state is DiscoveryLoaded && state.isEmpty);
});

/// Current candidate profile
final currentCandidateProvider = Provider<dynamic>((ref) {
  final state = ref.watch(discoveryControllerProvider);
  if (state is DiscoveryLoaded) {
    return state.currentProfile;
  }
  return null;
});

/// Can undo last swipe
final canUndoProvider = Provider<bool>((ref) {
  final state = ref.watch(discoveryControllerProvider);
  if (state is DiscoveryLoaded) {
    return state.canUndo;
  }
  return false;
});

/// Remaining candidates count
final remainingCandidatesProvider = Provider<int>((ref) {
  final state = ref.watch(discoveryControllerProvider);
  if (state is DiscoveryLoaded) {
    return state.remainingCount;
  }
  return 0;
});
