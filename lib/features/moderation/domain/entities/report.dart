import 'package:equatable/equatable.dart';

class Report extends Equatable {
  const Report({
    required this.id,
    required this.type, // 'user', 'post', 'message'
    required this.targetId,
    required this.reason,
    required this.description,
    required this.reportedBy,
    required this.createdAt,
    this.status, // 'pending', 'resolved', 'dismissed'
  });

  final String id;
  final String type;
  final String targetId;
  final String reason;
  final String description;
  final String reportedBy;
  final DateTime createdAt;
  final String? status;

  @override
  List<Object?> get props => [
    id,
    type,
    targetId,
    reason,
    description,
    reportedBy,
    createdAt,
    status,
  ];
}
