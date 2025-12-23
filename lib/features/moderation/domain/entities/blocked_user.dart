import 'package:equatable/equatable.dart';

class BlockedUser extends Equatable {
  const BlockedUser({required this.uid, required this.blockedAt});

  final String uid;
  final DateTime blockedAt;

  @override
  List<Object?> get props => [uid, blockedAt];
}
