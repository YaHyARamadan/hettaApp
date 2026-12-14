import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';

/// ViewModel for one money report's case file (plain text for the police).
final class EvidenceReportCubit extends LoadCubit<String> {
  EvidenceReportCubit(this._getEvidence, this._reportId);

  final GetEvidenceReportUseCase _getEvidence;
  final String _reportId;

  @override
  Future<Either<Failure, String>> request() => _getEvidence(_reportId);
}
