import '../repositories/moderation_repository.dart';

class BlockUser {
  BlockUser(this._repository);

  final ModerationRepository _repository;

  Future<void> call({required String myUid, required String targetUid}) {
    return _repository.blockUser(myUid: myUid, targetUid: targetUid);
  }
}
