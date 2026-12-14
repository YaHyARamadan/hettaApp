import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';

/// ViewModel for the rider's record on their account page.
final class RiderStatsCubit extends LoadCubit<RiderStats> {
  RiderStatsCubit(this._getStats);

  final GetRiderStatsUseCase _getStats;

  @override
  Future<Either<Failure, RiderStats>> request() => _getStats();
}
