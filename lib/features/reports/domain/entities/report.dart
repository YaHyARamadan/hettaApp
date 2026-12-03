import 'package:equatable/equatable.dart';

enum ReportStatus {
  open,
  inProgress,
  resolved;

  static ReportStatus parse(Object? value) => switch ('$value') {
    'in_progress' => ReportStatus.inProgress,
    'resolved' => ReportStatus.resolved,
    _ => ReportStatus.open,
  };

  String get wire => this == ReportStatus.inProgress ? 'in_progress' : name;
}

/// A customer's report: a subject, an optional order, and a thread.
final class Report extends Equatable {
  const Report({
    required this.id,
    required this.subject,
    required this.status,
    required this.updatedAt,
    this.orderId,
    this.customerName = '',
    this.customerEmail = '',
  });

  final String id;
  final String subject;
  final ReportStatus status;
  final DateTime updatedAt;
  final String? orderId;
  final String customerName;
  final String customerEmail;

  @override
  List<Object?> get props => [
    id,
    subject,
    status,
    updatedAt,
    orderId,
    customerName,
    customerEmail,
  ];
}

final class ReportMessage extends Equatable {
  const ReportMessage({
    required this.id,
    required this.body,
    required this.fromStaff,
    required this.isMine,
    required this.sentAt,
  });

  final String id;
  final String body;
  final bool fromStaff;
  final bool isMine;
  final DateTime sentAt;

  @override
  List<Object?> get props => [id, body, fromStaff, isMine, sentAt];
}
