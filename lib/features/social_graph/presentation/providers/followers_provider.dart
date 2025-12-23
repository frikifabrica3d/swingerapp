import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/follow_edge.dart';
import '../../domain/usecases/list_followers.dart';
import 'social_graph_controller.dart';

/// Notifier for managing followers list with pagination.
class FollowersNotifier extends StateNotifier<AsyncValue<List<FollowEdge>>> {
  final ListFollowers _listFollowers;
  final String _uid;

  FollowersNotifier(this._listFollowers, this._uid)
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

    final result = await _listFollowers(_uid, limit: 20);

    result.fold(
      (failure) =>
          state = AsyncValue.error(failure.message, StackTrace.current),
      (edges) {
        if (edges.isNotEmpty) {
          _lastUid = edges.last.fromUid;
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

    final result = await _listFollowers(_uid, limit: 20, lastUid: _lastUid);

    result.fold(
      (failure) {
        _isLoadingMore = false;
      },
      (newEdges) {
        if (newEdges.isEmpty) {
          _hasMore = false;
        } else {
          _lastUid = newEdges.last.fromUid;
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

final followersProvider = StateNotifierProvider.autoDispose
    .family<FollowersNotifier, AsyncValue<List<FollowEdge>>, String>(
  (ref, uid) {
    final repo = ref.watch(socialGraphRepositoryProvider);
    return FollowersNotifier(ListFollowers(repo), uid);
  },
);
