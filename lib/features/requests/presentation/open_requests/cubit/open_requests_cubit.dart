import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/requests/data/requests_service.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';

/// ViewModel for riders: open "order anything" requests and their offers.
final class OpenRequestsCubit extends LoadCubit<List<CustomRequest>> {
  OpenRequestsCubit();

  final RequestsService _service = RequestsService();

  @override
  Future<List<CustomRequest>> request() => _service.open();

  Future<Failure?> offer({
    required String requestId,
    required int itemsInPiasters,
    required int extraInPiasters,
    String note = '',
  }) async {
    try {
      await _service.offer(
        requestId: requestId,
        itemsInPiasters: itemsInPiasters,
        extraInPiasters: extraInPiasters,
        note: note,
      );
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}
