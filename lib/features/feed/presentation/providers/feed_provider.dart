import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../posts/domain/entities/post.dart';
import '../../../posts/data/datasources/posts_firestore_datasource.dart';
import '../../../moderation/presentation/providers/moderation_provider.dart';

import '../../data/datasources/feed_datasource.dart';
import '../../data/repositories/feed_repository_impl.dart';
import '../../domain/usecases/get_home_feed.dart';

// FEED REPOSITORY PROVIDER
final feedRepositoryProvider = Provider((ref) {
  return FeedRepositoryImpl(
    remoteDataSource: FeedDataSourceImpl(),
    postsDataSource: PostsFirestoreDataSourceImpl(),
  );
});

// FEED CONTROLLER
class FeedNotifier extends StateNotifier<AsyncValue<List<Post>>> {
  final GetHomeFeed _getHomeFeed;
  final Ref _ref;

  FeedNotifier(this._getHomeFeed, this._ref)
    : super(const AsyncValue.loading()) {
    loadInitial();
  }

  String? _lastPostId;
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  bool _isLoadingMore = false;

  Future<void> loadInitial() async {
    state = const AsyncValue.loading();
    _lastPostId = null;
    _hasMore = true;

    final result = await _getHomeFeed(limit: 10);

    result.fold(
      (failure) =>
          state = AsyncValue.error(failure.message, StackTrace.current),
      (posts) {
        final filteredPosts = _filterBlockedUsers(posts);
        if (filteredPosts.isNotEmpty) {
          _lastPostId = filteredPosts.last.id;
        }
        if (filteredPosts.length < 10) {
          _hasMore = false;
        }
        state = AsyncValue.data(filteredPosts);
      },
    );
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore || state.hasError) return;

    _isLoadingMore = true;
    final currentPosts = state.value ?? [];

    final result = await _getHomeFeed(limit: 10, lastPostId: _lastPostId);

    result.fold(
      (failure) {
        _isLoadingMore = false;
      },
      (newPosts) {
        final filteredNewPosts = _filterBlockedUsers(newPosts);
        if (filteredNewPosts.isEmpty) {
          _hasMore = false;
        } else {
          _lastPostId = filteredNewPosts.last.id;
        }
        if (filteredNewPosts.length < 10) {
          _hasMore = false;
        }

        state = AsyncValue.data([...currentPosts, ...filteredNewPosts]);
        _isLoadingMore = false;
      },
    );
  }

  void updatePost(Post updatedPost) {
    state.whenData((posts) {
      final index = posts.indexWhere((p) => p.id == updatedPost.id);
      if (index != -1) {
        final newPosts = List<Post>.from(posts);
        newPosts[index] = updatedPost;
        state = AsyncValue.data(newPosts);
      }
    });
  }

  Future<void> refresh() async {
    await loadInitial();
  }

  /// Filters out posts from blocked users
  List<Post> _filterBlockedUsers(List<Post> posts) {
    final blockedIds = _ref.read(blockedUserIdsProvider);
    return posts.where((post) => !blockedIds.contains(post.authorId)).toList();
  }
}

final feedControllerProvider =
    StateNotifierProvider.autoDispose<FeedNotifier, AsyncValue<List<Post>>>((
      ref,
    ) {
      final repo = ref.watch(feedRepositoryProvider);
      return FeedNotifier(GetHomeFeed(repo), ref);
    });
