import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';

/// ViewModel for riders: open "order anything" requests and their offers.
final class OpenRequestsCubit extends LoadCubit<List<CustomRequest>> {
  OpenRequestsCubit(this._open, this._offer);

  final GetOpenRequestsUseCase _open;
  final MakeOfferUseCase _offer;

  @override
  Future<Either<Failure, List<CustomRequest>>> request() => _open();

  Future<Failure?> offer({
    required String requestId,
    required int itemsInPiasters,
    required int deliveryInPiasters,
    String note = '',
  }) async {
    final result = await _offer(
      requestId: requestId,
      itemsInPiasters: itemsInPiasters,
      deliveryInPiasters: deliveryInPiasters,
      note: note,
    );
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }
}
