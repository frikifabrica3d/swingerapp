import '../../domain/entities/match.dart';
import '../../domain/repositories/matches_repository.dart';
import '../datasources/matches_firestore_datasource.dart';

class MatchesRepositoryImpl implements MatchesRepository {
  MatchesRepositoryImpl({required MatchesFirestoreDatasource datasource})
    : _datasource = datasource;

  final MatchesFirestoreDatasource _datasource;

  @override
  Future<List<Match>> getMatches({
    required String userId,
    int limit = 20,
    String? cursor,
  }) async {
    return _datasource.getMatches(userId: userId, limit: limit, cursor: cursor);
  }

  @override
  Future<bool> checkMatchExists({
    required String userId1,
    required String userId2,
  }) async {
    final match = await _datasource.getMatchBetween(
      userId1: userId1,
      userId2: userId2,
    );
    return match != null;
  }

  @override
  Future<void> deleteMatch(String matchId) async {
    return _datasource.deleteMatch(matchId);
  }
}
