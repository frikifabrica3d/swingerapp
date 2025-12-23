import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/follow_edge.dart';
import '../../domain/usecases/list_following.dart';
import 'social_graph_controller.dart';

/// Notifier for managing following list with pagination.
class FollowingNotifier extends StateNotifier<AsyncValue<List<FollowEdge>>> {
  final ListFollowing _listFollowing;
  final String _uid;

  FollowingNotifier(this._listFollowing, this._uid)
      : super(const AsyncValue.loading()) {
    loadInitial();
  }

  String? _lastUid;
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  bool _isLoadingMore = false;

  Future<void> loadInitial() async {
    state = const AsyncValue.loading();
    _lastUid = null;
    _hasMore = true;

    final result = await _listFollowing(_uid, limit: 20);

    result.fold(
      (failure) =>
          state = AsyncValue.error(failure.message, StackTrace.current),
      (edges) {
        if (edges.isNotEmpty) {
          _lastUid = edges.last.toUid;
        }
        if (edges.length < 20) {
          _hasMore = false;
        }
        state = AsyncValue.data(edges);
      },
    );
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore || state.hasError) return;

    _isLoadingMore = true;
    final currentEdges = state.value ?? [];

    final result = await _listFollowing(_uid, limit: 20, lastUid: _lastUid);

    result.fold(
      (failure) {
        _isLoadingMore = false;
      },
      (newEdges) {
        if (newEdges.isEmpty) {
          _hasMore = false;
        } else {
          _lastUid = newEdges.last.toUid;
        }
        if (newEdges.length < 20) {
          _hasMore = false;
        }

        state = AsyncValue.data([...currentEdges, ...newEdges]);
        _isLoadingMore = false;
      },
    );
  }

  Future<void> refresh() async {
    await loadInitial();
  }
}

final followingProvider = StateNotifierProvider.autoDispose
    .family<FollowingNotifier, AsyncValue<List<FollowEdge>>, String>(
  (ref, uid) {
    final repo = ref.watch(socialGraphRepositoryProvider);
    return FollowingNotifier(ListFollowing(repo), uid);
  },
);
