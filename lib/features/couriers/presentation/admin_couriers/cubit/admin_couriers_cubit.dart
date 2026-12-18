import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/couriers/data/couriers_service.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';

final class AdminCouriersCubit extends LoadCubit<List<CourierApplication>> {
  AdminCouriersCubit();

  final CouriersService _service = CouriersService();
  bool _pending = true;

  bool get showsPending => _pending;

  @override
  Future<List<CourierApplication>> request() =>
      _service.applications(pending: _pending);

  Future<void> showPending(bool pending) async {
    if (_pending == pending && state is Loaded) return;
    _pending = pending;
    await load();
  }

  Future<Failure?> review(
    CourierApplication application, {
    required bool approve,
    String reason = '',
  }) async {
    try {
      await _service.review(application.id, approve: approve, reason: reason);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<String?> paperLink(String path) async {
    try {
      return await _service.paperLink(path);
    } catch (_) {
      return null;
    }
  }
}
