import '../repositories/moderation_repository.dart';

class ReportContent {
  ReportContent(this._repository);

  final ModerationRepository _repository;

  Future<void> call({
    required String myUid,
    required String targetId,
    required String type,
    required String reason,
    String? description,
  }) {
    return _repository.reportContent(
      myUid: myUid,
      targetId: targetId,
      type: type,
      reason: reason,
      description: description,
    );
  }
}
