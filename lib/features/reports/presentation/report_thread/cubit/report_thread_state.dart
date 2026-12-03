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
  });

  final List<ReportMessage> messages;
  final ReportStatus status;
  final bool isLoading;
  final bool isSending;
  final Failure? failure;

  ReportThreadState copyWith({
    List<ReportMessage>? messages,
    ReportStatus? status,
    bool? isLoading,
    bool? isSending,
    Failure? failure,
  }) => ReportThreadState(
    messages: messages ?? this.messages,
    status: status ?? this.status,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    failure: failure,
  );

  @override
  List<Object?> get props => [messages, status, isLoading, isSending, failure];
}
