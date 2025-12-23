/// Firestore collection and document paths.
/// Centralized path definitions for consistency and safety.
/// Always use these helpers instead of hardcoding strings.
class FirestorePaths {
  FirestorePaths._();

  // ============ Root Collections ============

  /// Users collection
  static const String users = 'users';

  /// Usernames collection (for uniqueness check)
  static const String usernames = 'usernames';

  /// Posts collection (global)
  static const String posts = 'posts';

  /// Matches collection
  static const String matches = 'matches';

  /// Swipes collection
  static const String swipes = 'swipes';

  /// Reports collection
  static const String reports = 'reports';

  /// App metadata collection
  static const String metadata = 'metadata';

  // ============ User Document Paths ============

  /// User document path
  static String userDoc(String uid) => '$users/$uid';

  /// Username document path (for uniqueness)
  static String usernameDoc(String username) => '$usernames/$username';

  // ============ User Subcollections ============

  /// User's posts subcollection
  static String userPosts(String uid) => '$users/$uid/posts';

  /// Specific user post
  static String userPost(String uid, String postId) =>
      '$users/$uid/posts/$postId';

  /// User's followers subcollection
  static String userFollowers(String uid) => '$users/$uid/followers';

  /// Specific follower doc
  static String userFollower(String uid, String followerId) =>
      '$users/$uid/followers/$followerId';

  /// User's following subcollection
  static String userFollowing(String uid) => '$users/$uid/following';

  /// Specific following doc
  static String userFollowingDoc(String uid, String followingId) =>
      '$users/$uid/following/$followingId';

  /// User's notifications subcollection
  static String userNotifications(String uid) => '$users/$uid/notifications';

  /// Specific notification doc
  static String userNotification(String uid, String notificationId) =>
      '$users/$uid/notifications/$notificationId';

  /// User's chats subcollection (references to chat docs)
  static String userChats(String uid) => '$users/$uid/chats';

  /// User's blocked list
  static String userBlocked(String uid) => '$users/$uid/blocked';

  /// Specific blocked user doc
  static String userBlockedDoc(String uid, String blockedId) =>
      '$users/$uid/blocked/$blockedId';

  /// User's swipes (sent)
  static String userSwipes(String uid) => '$users/$uid/swipes';

  /// Specific swipe doc
  static String userSwipe(String uid, String targetId) =>
      '$users/$uid/swipes/$targetId';

  /// User's photos subcollection
  static String userPhotos(String uid) => '$users/$uid/photos';

  /// Specific photo doc
  static String userPhoto(String uid, String photoId) =>
      '$users/$uid/photos/$photoId';

  // ============ Post Subcollections ============

  /// Post comments subcollection
  static String postComments(String postId) => '$posts/$postId/comments';

  /// Specific comment doc
  static String postComment(String postId, String commentId) =>
      '$posts/$postId/comments/$commentId';

  /// Post likes subcollection (doc id = uid for idempotency)
  static String postLikes(String postId) => '$posts/$postId/likes';

  /// Specific like doc
  static String postLike(String postId, String uid) =>
      '$posts/$postId/likes/$uid';

  // ============ Chat Paths ============

  /// Chats collection (global)
  static const String chats = 'chats';

  /// Specific chat doc
  static String chatDoc(String chatId) => '$chats/$chatId';

  /// Chat messages subcollection
  static String chatMessages(String chatId) => '$chats/$chatId/messages';

  /// Specific message doc
  static String chatMessage(String chatId, String messageId) =>
      '$chats/$chatId/messages/$messageId';

  // ============ Match Paths ============

  /// Specific match doc
  static String matchDoc(String matchId) => '$matches/$matchId';

  // ============ Helper Methods ============

  /// Generate a composite ID for a symmetric relationship (e.g., chat between two users)
  /// Always returns IDs in sorted order for consistency
  static String symmetricId(String id1, String id2) {
    final sorted = [id1, id2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  /// Parse a symmetric ID back to its components
  static List<String> parseSymmetricId(String compositeId) {
    return compositeId.split('_');
  }
}
