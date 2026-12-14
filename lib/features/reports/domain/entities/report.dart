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
    this.isMoney = false,
    this.riderName = '',
    this.riderPhone = '',
    this.claimedInPiasters,
    this.refundInPiasters,
    this.decided = false,
    this.isOrderProblem = false,
    this.customerPhone = '',
    this.creditGivenInPiasters = 0,
    this.codeGiven = '',
  });

  final String id;
  final String subject;
  final ReportStatus status;
  final DateTime updatedAt;
  final String? orderId;
  final String customerName;
  final String customerEmail;

  /// A money report against the order's rider (migration 0026). The order
  /// chat is its evidence, and only the admin decides it.
  final bool isMoney;
  final String riderName;

  /// Shown to customer service and admins only.
  final String riderPhone;
  final int? claimedInPiasters;
  final int? refundInPiasters;

  /// The admin's decision is made: refund, penalty and the rider's account.
  final bool decided;

  /// A problem the customer reported from one of their orders (0036).
  final bool isOrderProblem;

  /// Shown to customer service and admins only.
  final String customerPhone;

  /// What customer service gave to make it right: Hetta credit, and a
  /// discount code; 0 and empty for none yet.
  final int creditGivenInPiasters;
  final String codeGiven;

  @override
  List<Object?> get props => [
    id,
    subject,
    status,
    updatedAt,
    orderId,
    customerName,
    customerEmail,
    isMoney,
    riderName,
    riderPhone,
    claimedInPiasters,
    refundInPiasters,
    decided,
    isOrderProblem,
    customerPhone,
    creditGivenInPiasters,
    codeGiven,
  ];
}

final class ReportMessage extends Equatable {
  const ReportMessage({
    required this.id,
    required this.body,
    required this.fromStaff,
    required this.isMine,
    required this.sentAt,
    this.photoUrl,
  });

  final String id;
  final String body;
  final bool fromStaff;
  final bool isMine;
  final DateTime sentAt;

  /// A short-lived link to the screenshot sent with it, if any.
  final String? photoUrl;

  @override
  List<Object?> get props => [id, body, fromStaff, isMine, sentAt, photoUrl];
}
