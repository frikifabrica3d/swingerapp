import '../entities/blocked_user.dart';

abstract class ModerationRepository {
  Stream<List<BlockedUser>> getBlockedUsers(String uid);

  Future<void> blockUser({required String myUid, required String targetUid});

  Future<void> unblockUser({required String myUid, required String targetUid});

  Future<void> reportContent({
    required String myUid,
    required String targetId, // userId or postId
    required String type, // 'user', 'post', 'message'
    required String reason,
    String? description,
  });
}
