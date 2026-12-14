import 'package:equatable/equatable.dart';

/// One change to an order, for the admin's activity log.
final class ActivityEntry extends Equatable {
  const ActivityEntry({
    required this.orderId,
    required this.actorName,
    required this.actorRole,
    required this.kind,
    required this.detail,
    required this.at,
  });

  final String orderId;
  final String actorName;
  final String actorRole;

  /// placed, status, claimed, released, fee_proposed, fee_accepted,
  /// fee_declined, admin_cancel (the detail is the reason).
  final String kind;
  final String detail;
  final DateTime at;

  @override
  List<Object?> get props => [orderId, actorName, actorRole, kind, detail, at];
}
