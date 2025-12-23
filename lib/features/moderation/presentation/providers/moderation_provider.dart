import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/moderation_repository.dart';
import '../../domain/usecases/block_user.dart';
import '../../domain/usecases/unblock_user.dart';
import '../../domain/usecases/report_content.dart';
import '../../domain/usecases/get_blocked_users.dart';
import '../../data/datasources/moderation_firestore_datasource.dart';
import '../../data/repositories/moderation_repository_impl.dart';
import '../../domain/entities/blocked_user.dart';

// REPO
final moderationRepositoryProvider = Provider<ModerationRepository>((ref) {
  return ModerationRepositoryImpl(ModerationFirestoreDatasource());
});

// USECASES
final getBlockedUsersProvider = Provider((ref) {
  return GetBlockedUsers(ref.watch(moderationRepositoryProvider));
});
final blockUserProvider = Provider((ref) {
  return BlockUser(ref.watch(moderationRepositoryProvider));
});
final unblockUserProvider = Provider((ref) {
  return UnblockUser(ref.watch(moderationRepositoryProvider));
});
final reportContentProvider = Provider((ref) {
  return ReportContent(ref.watch(moderationRepositoryProvider));
});

// STREAM - Raw list
final blockedUsersStreamProvider =
    StreamProvider.autoDispose<List<BlockedUser>>((ref) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return const Stream.empty();

      return ref.watch(getBlockedUsersProvider)(user.uid);
    });

// PROVIDER - Set of IDs (for O(1) lookups in other features)
final blockedUserIdsProvider = Provider.autoDispose<Set<String>>((ref) {
  final blockedListAsync = ref.watch(blockedUsersStreamProvider);

  return blockedListAsync.maybeWhen(
    data: (users) => users.map((u) => u.uid).toSet(),
    orElse: () => <String>{},
  );
});

// CONTROLLER - For Actions
class ModerationController extends StateNotifier<AsyncValue<void>> {
  ModerationController({
    required this.blockUser,
    required this.unblockUser,
    required this.reportContent,
  }) : super(const AsyncValue.data(null));

  final BlockUser blockUser;
  final UnblockUser unblockUser;
  final ReportContent reportContent;

  Future<void> block(String targetUid) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => blockUser(myUid: myUid, targetUid: targetUid),
    );
  }

  Future<void> unblock(String targetUid) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => unblockUser(myUid: myUid, targetUid: targetUid),
    );
  }

  Future<void> report({
    required String targetId,
    required String type,
    required String reason,
    String? description,
  }) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => reportContent(
        myUid: myUid,
        targetId: targetId,
        type: type,
        reason: reason,
        description: description,
      ),
    );
  }
}

final moderationControllerProvider =
    StateNotifierProvider<ModerationController, AsyncValue<void>>((ref) {
      return ModerationController(
        blockUser: ref.watch(blockUserProvider),
        unblockUser: ref.watch(unblockUserProvider),
        reportContent: ref.watch(reportContentProvider),
      );
    });
