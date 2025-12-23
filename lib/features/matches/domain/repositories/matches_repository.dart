import '../entities/match.dart';

/// Contract for matches operations.
abstract class MatchesRepository {
  /// Get user's matches.
  Future<List<Match>> getMatches({
    required String userId,
    int limit = 20,
    String? cursor,
  });

  /// Check if a match exists between two users.
  Future<bool> checkMatchExists({
    required String userId1,
    required String userId2,
  });

  /// Unmatch/Delete a match
  Future<void> deleteMatch(String matchId);
}
