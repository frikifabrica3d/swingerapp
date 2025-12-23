import '../entities/blocked_user.dart';
import '../repositories/moderation_repository.dart';

class GetBlockedUsers {
  GetBlockedUsers(this._repository);

  final ModerationRepository _repository;

  Stream<List<BlockedUser>> call(String uid) {
    return _repository.getBlockedUsers(uid);
  }
}
