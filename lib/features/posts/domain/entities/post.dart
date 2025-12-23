import 'package:equatable/equatable.dart';

class Post extends Equatable {
  final String id;
  final String authorId;
  final String content;
  final List<String> mediaUrls;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
  final bool isLikedByMe; // Computed or fetched

  const Post({
    required this.id,
    required this.authorId,
    required this.content,
    this.mediaUrls = const [],
    required this.createdAt,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLikedByMe = false,
  });

  @override
  List<Object?> get props => [
    id,
    authorId,
    content,
    mediaUrls,
    createdAt,
    likeCount,
    commentCount,
    isLikedByMe,
  ];

  Post copyWith({
    String? id,
    String? authorId,
    String? content,
    List<String>? mediaUrls,
    DateTime? createdAt,
    int? likeCount,
    int? commentCount,
    bool? isLikedByMe,
  }) {
    return Post(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      content: content ?? this.content,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
    );
  }
}
