import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/data/rider_service.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';

/// ViewModel for the ratings the rider got and gave.
final class RiderRatingsCubit extends LoadCubit<List<RiderRating>> {
  RiderRatingsCubit();

  final RiderService _service = RiderService();

  @override
  Future<List<RiderRating>> request() => _service.getRatings();
}
