import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';

final class ReportThreadState extends Equatable {
  const ReportThreadState({
    this.messages = const [],
    this.status = ReportStatus.open,
    this.isLoading = true,
    this.isSending = false,
    this.failure,
    this.decided = false,
    this.isDeciding = false,
    this.creditGivenInPiasters = 0,
    this.codeGiven = '',
    this.isCompensating = false,
  });

  final List<ReportMessage> messages;
  final ReportStatus status;
  final bool isLoading;
  final bool isSending;
  final Failure? failure;

  /// A money report the admin has decided.
  final bool decided;
  final bool isDeciding;

  /// What customer service gave on this report to make it right.
  final int creditGivenInPiasters;
  final String codeGiven;
  final bool isCompensating;

  ReportThreadState copyWith({
    List<ReportMessage>? messages,
    ReportStatus? status,
    bool? isLoading,
    bool? isSending,
    Failure? failure,
    bool? decided,
    bool? isDeciding,
    int? creditGivenInPiasters,
    String? codeGiven,
    bool? isCompensating,
  }) => ReportThreadState(
    messages: messages ?? this.messages,
    status: status ?? this.status,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    failure: failure,
    decided: decided ?? this.decided,
    isDeciding: isDeciding ?? this.isDeciding,
    creditGivenInPiasters: creditGivenInPiasters ?? this.creditGivenInPiasters,
    codeGiven: codeGiven ?? this.codeGiven,
    isCompensating: isCompensating ?? this.isCompensating,
  );

  @override
  List<Object?> get props => [
    messages,
    status,
    isLoading,
    isSending,
    failure,
    decided,
    isDeciding,
    creditGivenInPiasters,
    codeGiven,
    isCompensating,
  ];
}
