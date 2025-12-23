import '../entities/chat_message.dart';

abstract class ChatRepository {
  /// Stream of messages for a given match/thread.
  Stream<List<ChatMessage>> getMessages({
    required String matchId,
    int limit = 50,
  });

  /// Send a text message to the thread.
  Future<void> sendMessage({
    required String matchId,
    required String text,
    required String senderId,
  });

  /// Mark the thread as read by the user.
  Future<void> markRead({required String matchId, required String userId});
}
