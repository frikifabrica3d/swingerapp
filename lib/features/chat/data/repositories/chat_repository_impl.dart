import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_firestore_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({required ChatFirestoreDatasource datasource})
    : _datasource = datasource;

  final ChatFirestoreDatasource _datasource;

  @override
  Stream<List<ChatMessage>> getMessages({
    required String matchId,
    int limit = 50,
  }) {
    return _datasource.getMessages(matchId: matchId, limit: limit);
  }

  @override
  Future<void> sendMessage({
    required String matchId,
    required String text,
    required String senderId,
  }) async {
    return _datasource.sendMessage(
      matchId: matchId,
      text: text,
      senderId: senderId,
    );
  }

  @override
  Future<void> markRead({
    required String matchId,
    required String userId,
  }) async {
    return _datasource.markRead(matchId: matchId, userId: userId);
  }
}
