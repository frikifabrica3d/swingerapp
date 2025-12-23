import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/toggle_like_post.dart';
import '../providers/posts_providers.dart';
import 'post_actions_bar.dart';

class PostCard extends ConsumerWidget {
  final Post post;
  final Function(Post) onPostUpdated;

  const PostCard({super.key, required this.post, required this.onPostUpdated});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authorProfile = ref.watch(userProfileProvider(post.authorId));

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          ListTile(
            leading: authorProfile.when(
              data: (profile) => CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                backgroundImage: profile?.photoUrl != null
                    ? NetworkImage(profile!.photoUrl!)
                    : null,
                child: profile?.photoUrl == null
                    ? Icon(
                        Icons.person,
                        color: theme.colorScheme.onPrimaryContainer,
                      )
                    : null,
              ),
              loading: () => CircleAvatar(
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
              error: (_, __) => CircleAvatar(
                backgroundColor: theme.colorScheme.errorContainer,
                child: Icon(
                  Icons.person,
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            title: authorProfile.when(
              data: (profile) => Text(profile?.fullName ?? 'Usuario'),
              loading: () => const Text('Cargando...'),
              error: (_, __) => const Text('Usuario'),
            ),
            subtitle: Text(DateTimeUtils.timeAgo(post.createdAt)),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {},
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(post.content),
          ),

          if (post.mediaUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                height: 200,
                width: double.infinity,
                child: Image.network(
                  post.mediaUrls.first,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Center(child: Icon(Icons.error)),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ),

          const Divider(),

          // Actions
          PostActionsBar(
            post: post,
            onLike: () async {
              // Optimistic Update
              final isLiked = !post.isLikedByMe;
              final newCount = isLiked
                  ? post.likeCount + 1
                  : post.likeCount - 1;
              final updatedPost = post.copyWith(
                isLikedByMe: isLiked,
                likeCount: newCount,
              );

              onPostUpdated(updatedPost);

              // Call API
              final repo = ref.read(postsRepositoryProvider);
              final result = await ToggleLikePost(repo)(post.id, isLiked);

              result.fold((failure) {
                // Rollback
                onPostUpdated(post);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: ${failure.message}')),
                );
              }, (_) {});
            },
            onComment: () {
              // Navigate to post detail which will have comments
              context.push('/post/${post.id}');
            },
          ),
        ],
      ),
    );
  }
}
