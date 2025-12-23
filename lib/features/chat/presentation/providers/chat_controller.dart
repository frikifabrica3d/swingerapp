import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/datasources/chat_firestore_datasource.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(datasource: ChatFirestoreDatasource());
});

final chatMessagesProvider = StreamProvider.family<List<ChatMessage>, String>((
  ref,
  matchId,
) {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getMessages(matchId: matchId);
});

class ChatController extends StateNotifier<AsyncValue<void>> {
  ChatController(this._repository) : super(const AsyncValue.data(null));

  final ChatRepository _repository;

  Future<void> sendMessage(String matchId, String text, String senderId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _repository.sendMessage(
        matchId: matchId,
        text: text,
        senderId: senderId,
      ),
    );
  }

  Future<void> markRead(String matchId, String userId) async {
    // Fire and forget, no state loading needed for read receipts usually
    // to avoid UI flicker. Or we can handle errors silently.
    try {
      await _repository.markRead(matchId: matchId, userId: userId);
    } catch (_) {
      // Ignore read receipt failure
    }
  }
}

final chatControllerProvider =
    StateNotifierProvider<ChatController, AsyncValue<void>>((ref) {
      return ChatController(ref.watch(chatRepositoryProvider));
    });
