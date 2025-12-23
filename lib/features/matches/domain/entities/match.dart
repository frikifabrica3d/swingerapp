// =============================================================================
// MATCH ENTITY
// =============================================================================

class Match {
  const Match({
    required this.id,
    required this.participants,
    required this.createdAt,
    this.lastMessage,
    this.lastMessageTime,
    this.readBy = const [],
  });

  /// Unique match ID
  final String id;

  /// IDs of the two users involved
  final List<String> participants;

  /// When the match was created
  final DateTime createdAt;

  /// Snippet of the last message
  final String? lastMessage;

  /// Timestamp of last message
  final DateTime? lastMessageTime;

  /// List of user IDs who have read the last message
  final List<String> readBy;

  /// Get the ID of the other participant
  String getPartnerId(String myUid) {
    return participants.firstWhere((uid) => uid != myUid, orElse: () => '');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Match && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
