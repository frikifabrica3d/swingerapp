import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failure.dart';
import '../../data/datasources/posts_firestore_datasource.dart';
import '../../data/datasources/posts_storage_datasource.dart';
import '../../data/repositories/posts_repository_impl.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/posts_repository.dart';
import '../../domain/usecases/add_comment.dart';
import '../../domain/usecases/create_post.dart';
import '../../domain/usecases/get_comments.dart';
import '../../domain/usecases/toggle_like_post.dart';

// STORAGE DATASOURCE PROVIDER
final postsStorageDataSourceProvider = Provider<PostsStorageDataSource>((ref) {
  return PostsStorageDataSourceImpl();
});

// REPOSITORY PROVIDER
final postsRepositoryProvider = Provider<PostsRepository>((ref) {
  return PostsRepositoryImpl(remoteDataSource: PostsFirestoreDataSourceImpl());
});

// CREATE POST CONTROLLER
final createPostControllerProvider =
    StateNotifierProvider.autoDispose<CreatePostController, AsyncValue<double?>>((
      ref,
    ) {
      final repo = ref.watch(postsRepositoryProvider);
      final storage = ref.watch(postsStorageDataSourceProvider);
      return CreatePostController(CreatePost(repo), storage);
    });

class CreatePostController extends StateNotifier<AsyncValue<double?>> {
  final CreatePost _createPost;
  final PostsStorageDataSource _storage;

  CreatePostController(this._createPost, this._storage)
    : super(const AsyncValue.data(null));

  /// Create post with text only
  Future<void> createPost({
    required String content,
    List<String>? mediaUrls,
  }) async {
    state = const AsyncValue.loading();
    final result = await _createPost(content: content, mediaUrls: mediaUrls);
    result.fold(
      (failure) => state = AsyncValue.error(
        failure is ServerFailure ? failure.message : 'Unknown error',
        StackTrace.current,
      ),
      (_) => state = const AsyncValue.data(null),
    );
  }

  /// Create post with local media files (uploads them first)
  Future<void> createPostWithMedia({
    required String content,
    required List<File> mediaFiles,
  }) async {
    if (mediaFiles.isEmpty) {
      return createPost(content: content);
    }

    try {
      // Generate post ID first (for storage path)
      final postId = const Uuid().v4();

      // Start upload
      state = const AsyncValue.loading();

      // Upload all media files
      final uploadResults = <PostMediaUploadResult>[];
      for (int i = 0; i < mediaFiles.length; i++) {
        final file = mediaFiles[i];

        // Update progress
        final progress = i / mediaFiles.length;
        state = AsyncValue.data(progress);

        try {
          final result = await _storage.uploadPostMedia(
            postId: postId,
            file: file,
          );
          uploadResults.add(result);
        } catch (e) {
          // If upload fails, try to cleanup already uploaded files
          await _cleanupUploadedMedia(uploadResults);
          state = AsyncValue.error(
            'Error al subir imagen ${i + 1}: $e',
            StackTrace.current,
          );
          return;
        }
      }

      // All uploads successful, create post
      final mediaUrls = uploadResults.map((r) => r.downloadUrl).toList();
      final result = await _createPost(
        content: content,
        mediaUrls: mediaUrls,
      );

      result.fold(
        (failure) {
          // Post creation failed, cleanup uploaded media
          _cleanupUploadedMedia(uploadResults);
          state = AsyncValue.error(
            failure is ServerFailure ? failure.message : 'Unknown error',
            StackTrace.current,
          );
        },
        (_) => state = const AsyncValue.data(1.0), // 100% complete
      );
    } catch (e) {
      state = AsyncValue.error(
        'Error inesperado: $e',
        StackTrace.current,
      );
    }
  }

  Future<void> _cleanupUploadedMedia(List<PostMediaUploadResult> results) async {
    if (results.isEmpty) return;
    try {
      final paths = results.map((r) => r.storagePath).toList();
      await _storage.deletePostMediaBatch(paths);
    } catch (e) {
      // Cleanup failed, but we already notified user of main error
      // Log this for monitoring in production
    }
  }
}

// POST DETAIL CONTROLLER
class PostDetailNotifier extends AutoDisposeFamilyAsyncNotifier<Post, String> {
  @override
  Future<Post> build(String arg) async {
    final repo = ref.read(postsRepositoryProvider);
    final result = await repo.getPost(arg);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (post) => post,
    );
  }

  Future<void> toggleLike() async {
    final currentPost = state.value;
    if (currentPost == null) return;

    final oldState = currentPost;
    final isLiked = !oldState.isLikedByMe;
    final newCount = isLiked ? oldState.likeCount + 1 : oldState.likeCount - 1;

    // Optimistic update
    state = AsyncValue.data(
      currentPost.copyWith(isLikedByMe: isLiked, likeCount: newCount),
    );

    final repo = ref.read(postsRepositoryProvider);
    final result = await ToggleLikePost(repo)(currentPost.id, isLiked);

    result.fold(
      (failure) {
        state = AsyncValue.data(oldState);
      },
      (_) {}, // Success
    );
  }

  void incrementCommentCount() {
    state.whenData((post) {
      state = AsyncValue.data(
        post.copyWith(commentCount: post.commentCount + 1),
      );
    });
  }
}

final postDetailControllerProvider = AsyncNotifierProvider.autoDispose
    .family<PostDetailNotifier, Post, String>(() => PostDetailNotifier());

// COMMENTS PAGINATION CONTROLLER
class CommentsNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<Comment>, String> {
  String? _lastCommentId;
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  @override
  Future<List<Comment>> build(String arg) async {
    _lastCommentId = null;
    _hasMore = true;
    return _fetchComments(arg, null);
  }

  Future<List<Comment>> _fetchComments(String postId, String? lastId) async {
    final repo = ref.read(postsRepositoryProvider);
    final result = await GetComments(repo)(
      postId,
      lastCommentId: lastId,
      limit: 20,
    );
    return result.fold(
      (failure) {
        // Return empty list on failure for list view? Or throw to show error state?
        // Throwing allows AsyncValue.error.
        throw Exception(failure.message);
      },
      (comments) {
        if (comments.length < 20) _hasMore = false;
        if (comments.isNotEmpty) _lastCommentId = comments.last.id;
        return comments;
      },
    );
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;
    final currentList = state.value ?? [];

    final newComments = await _fetchComments(arg, _lastCommentId);
    state = AsyncValue.data([...currentList, ...newComments]);
  }

  Future<void> addComment(String content) async {
    final repo = ref.read(postsRepositoryProvider);
    final result = await AddComment(repo)(postId: arg, content: content);
    result.fold(
      (failure) {
        // Handle error via side effect? Or define separate state?
      },
      (_) {
        ref.invalidateSelf();
        ref
            .read(postDetailControllerProvider(arg).notifier)
            .incrementCommentCount();
      },
    );
  }
}

final commentsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CommentsNotifier, List<Comment>, String>(() => CommentsNotifier());
