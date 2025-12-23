import '../../domain/entities/blocked_user.dart';
import '../../domain/repositories/moderation_repository.dart';
import '../datasources/moderation_firestore_datasource.dart';

class ModerationRepositoryImpl implements ModerationRepository {
  ModerationRepositoryImpl(this._datasource);

  final ModerationFirestoreDatasource _datasource;

  @override
  Stream<List<BlockedUser>> getBlockedUsers(String uid) {
    return _datasource.getBlockedUsers(uid);
  }

  @override
  Future<void> blockUser({required String myUid, required String targetUid}) {
    return _datasource.blockUser(myUid: myUid, targetUid: targetUid);
  }

  @override
  Future<void> unblockUser({required String myUid, required String targetUid}) {
    return _datasource.unblockUser(myUid: myUid, targetUid: targetUid);
  }

  @override
  Future<void> reportContent({
    required String myUid,
    required String targetId,
    required String type,
    required String reason,
    String? description,
  }) {
    return _datasource.reportContent(
      myUid: myUid,
      targetId: targetId,
      type: type,
      reason: reason,
      description: description,
    );
  }
}
