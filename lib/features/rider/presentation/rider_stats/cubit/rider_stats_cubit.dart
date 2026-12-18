import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/data/rider_service.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';

/// ViewModel for the rider's record on their account page.
final class RiderStatsCubit extends LoadCubit<RiderStats> {
  RiderStatsCubit();

  final RiderService _service = RiderService();

  @override
  Future<RiderStats> request() => _service.getStats();
}
