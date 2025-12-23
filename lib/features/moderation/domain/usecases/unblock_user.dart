import '../repositories/moderation_repository.dart';

class UnblockUser {
  UnblockUser(this._repository);

  final ModerationRepository _repository;

  Future<void> call({required String myUid, required String targetUid}) {
    return _repository.unblockUser(myUid: myUid, targetUid: targetUid);
  }
}
