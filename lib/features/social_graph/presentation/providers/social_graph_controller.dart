import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../../data/datasources/social_graph_firestore_datasource.dart';
import '../../data/repositories/social_graph_repository_impl.dart';
import '../../domain/usecases/follow_user.dart';
import '../../domain/usecases/is_following.dart';
import '../../domain/usecases/unfollow_user.dart';

// REPOSITORY PROVIDER
final socialGraphRepositoryProvider = Provider((ref) {
  return SocialGraphRepositoryImpl(
    dataSource: SocialGraphFirestoreDataSource(),
  );
});

// FOLLOW STATUS PROVIDER
/// Provides the follow status between current user and target user.
/// Returns true if current user is following target user.
final followStatusProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, targetUid) async {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return false;

  final repo = ref.watch(socialGraphRepositoryProvider);
  final result = await IsFollowing(repo).call(currentUser.uid, targetUid);

  return result.fold(
    (failure) => false,
    (isFollowing) => isFollowing,
  );
});

// SOCIAL GRAPH CONTROLLER
/// Controller for follow/unfollow actions with optimistic updates.
class SocialGraphController extends StateNotifier<AsyncValue<void>> {
  final FollowUser _followUser;
  final UnfollowUser _unfollowUser;
  final Ref _ref;

  SocialGraphController(
    this._followUser,
    this._unfollowUser,
    this._ref,
  ) : super(const AsyncValue.data(null));

  /// Follow a user with optimistic UI update
  Future<void> followUser(String targetUid) async {
    final currentUser = _ref.read(currentUserProvider);
    if (currentUser == null) return;

    state = const AsyncValue.loading();

    // Optimistically update the follow status
    _ref.invalidate(followStatusProvider(targetUid));

    final result = await _followUser(currentUser.uid, targetUid);

    result.fold(
      (failure) {
        // Rollback on failure
        state = AsyncValue.error(failure.message, StackTrace.current);
        _ref.invalidate(followStatusProvider(targetUid));
      },
      (_) {
        state = const AsyncValue.data(null);
        // Invalidate related data
        _ref.invalidate(userProfileProvider(targetUid));
        _ref.invalidate(followStatusProvider(targetUid));
      },
    );
  }

  /// Unfollow a user with optimistic UI update
  Future<void> unfollowUser(String targetUid) async {
    final currentUser = _ref.read(currentUserProvider);
    if (currentUser == null) return;

    state = const AsyncValue.loading();

    // Optimistically update the follow status
    _ref.invalidate(followStatusProvider(targetUid));

    final result = await _unfollowUser(currentUser.uid, targetUid);

    result.fold(
      (failure) {
        // Rollback on failure
        state = AsyncValue.error(failure.message, StackTrace.current);
        _ref.invalidate(followStatusProvider(targetUid));
      },
      (_) {
        state = const AsyncValue.data(null);
        // Invalidate related data
        _ref.invalidate(userProfileProvider(targetUid));
        _ref.invalidate(followStatusProvider(targetUid));
      },
    );
  }
}

final socialGraphControllerProvider =
    StateNotifierProvider.autoDispose<SocialGraphController, AsyncValue<void>>(
  (ref) {
    final repo = ref.watch(socialGraphRepositoryProvider);
    return SocialGraphController(
      FollowUser(repo),
      UnfollowUser(repo),
      ref,
    );
  },
);
