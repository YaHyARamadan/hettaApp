import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';

final class OrderProblemState extends Equatable {
  const OrderProblemState({
    this.photo,
    this.isSending = false,
    this.failure,
    this.reportId,
  });

  /// The screenshot to send with it, if the customer picked one.
  final ReportPhoto? photo;
  final bool isSending;

  /// Why the last send failed; null otherwise.
  final Failure? failure;

  /// Set once the report reached customer service.
  final String? reportId;

  @override
  List<Object?> get props => [photo, isSending, failure, reportId];
}
