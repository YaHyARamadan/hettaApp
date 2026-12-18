import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/reports/data/reports_service.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';

/// ViewModel for the reports list (the customer's own, or all for staff).
final class ReportsCubit extends LoadCubit<List<Report>> {
  ReportsCubit();

  final ReportsService _service = ReportsService();

  @override
  Future<List<Report>> request() => _service.list();

  Future<Failure?> open({
    required String subject,
    required String body,
    String? orderId,
  }) async {
    try {
      await _service.open(subject: subject, body: body, orderId: orderId);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}
