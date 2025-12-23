import 'package:flutter/material.dart';
import '../../domain/entities/post.dart';

class PostActionsBar extends StatelessWidget {
  final Post post;
  final VoidCallback onLike;
  final VoidCallback onComment;

  const PostActionsBar({
    super.key,
    required this.post,
    required this.onLike,
    required this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onLike,
          icon: Icon(
            post.isLikedByMe ? Icons.favorite : Icons.favorite_border,
            color: post.isLikedByMe ? Colors.red : Colors.grey,
          ),
        ),
        Text('${post.likeCount}'),
        const SizedBox(width: 16),
        IconButton(
          onPressed: onComment,
          icon: const Icon(Icons.comment_outlined),
        ),
        Text('${post.commentCount}'),
        const Spacer(),
        // Share?
      ],
    );
  }
}
