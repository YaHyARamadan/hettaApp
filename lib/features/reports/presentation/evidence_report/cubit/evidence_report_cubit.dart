import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/reports/data/reports_service.dart';

/// ViewModel for one money report's case file (plain text for the police).
final class EvidenceReportCubit extends LoadCubit<String> {
  EvidenceReportCubit(this._reportId);

  final ReportsService _service = ReportsService();
  final String _reportId;

  @override
  Future<String> request() => _service.evidence(_reportId);
}
