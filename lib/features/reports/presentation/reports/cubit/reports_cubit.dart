import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';

/// ViewModel for the reports list (the customer's own, or all for staff).
final class ReportsCubit extends LoadCubit<List<Report>> {
  ReportsCubit(this._getReports, this._open);

  final GetReportsUseCase _getReports;
  final OpenReportUseCase _open;

  @override
  Future<Either<Failure, List<Report>>> request() => _getReports();

  Future<Failure?> open({
    required String subject,
    required String body,
    String? orderId,
  }) async {
    final result = await _open(subject: subject, body: body, orderId: orderId);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }
}
