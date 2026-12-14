import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';

/// ViewModel for the ratings the rider got and gave.
final class RiderRatingsCubit extends LoadCubit<List<RiderRating>> {
  RiderRatingsCubit(this._ratings);

  final GetRiderRatingsUseCase _ratings;

  @override
  Future<Either<Failure, List<RiderRating>>> request() => _ratings();
}
