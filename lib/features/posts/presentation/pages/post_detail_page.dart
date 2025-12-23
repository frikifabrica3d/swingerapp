import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/posts_providers.dart';
import '../widgets/post_card.dart';

class PostDetailPage extends ConsumerStatefulWidget {
  final String postId;

  const PostDetailPage({super.key, required this.postId});

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  final TextEditingController _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Watch logic for specific post
    final postState = ref.watch(postDetailControllerProvider(widget.postId));
    final commentsState = ref.watch(commentsControllerProvider(widget.postId));

    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  postState.when(
                    data: (post) => PostCard(
                      post: post,
                      onPostUpdated: (updated) {
                        // Update detail state
                        // But PostDetailNotifier manages state.
                        // PostCard callback might conflict or be redundant if we use provider actions.
                        // Optimistic update inside PostCard works, but here we view the Notifier's state.
                        // We should invoke Notifier method.
                      },
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                  const Divider(),
                  commentsState.when(
                    data: (comments) {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: comments.length,
                        itemBuilder: (context, index) {
                          final comment = comments[index];
                          return ListTile(
                            title: Text(comment.content),
                            subtitle: Text(comment.authorId),
                          );
                        },
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) =>
                        Center(child: Text('Error loading comments: $e')),
                  ),
                  // Pagination for comments? loadMore button?
                  if (ref
                      .read(commentsControllerProvider(widget.postId).notifier)
                      .hasMore)
                    TextButton(
                      onPressed: () {
                        ref
                            .read(
                              commentsControllerProvider(
                                widget.postId,
                              ).notifier,
                            )
                            .loadMore();
                      },
                      child: const Text('Ver más comentarios'),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      hintText: 'Escribe un comentario...',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () async {
                    if (_commentController.text.isEmpty) return;
                    await ref
                        .read(
                          commentsControllerProvider(widget.postId).notifier,
                        )
                        .addComment(_commentController.text);
                    _commentController.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
