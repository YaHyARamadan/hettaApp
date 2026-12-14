import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/usecases/couriers_usecases.dart';

/// ViewModel for the main admin's partner applications: those waiting for
/// a decision or the decided ones, the decision itself, and short-lived
/// links to the papers' pictures.
final class AdminCouriersCubit extends LoadCubit<List<CourierApplication>> {
  AdminCouriersCubit(this._list, this._review, this._link);

  final GetCourierApplicationsUseCase _list;
  final ReviewCourierApplicationUseCase _review;
  final GetCourierPaperLinkUseCase _link;

  bool _pending = true;

  /// True while the list shows the applications waiting for a decision.
  bool get showsPending => _pending;

  @override
  Future<Either<Failure, List<CourierApplication>>> request() =>
      _list(pending: _pending);

  Future<void> showPending(bool pending) async {
    if (_pending == pending && state is Loaded) return;
    _pending = pending;
    await load();
  }

  /// Approves, or rejects with [reason]. Null when done; the list reloads.
  Future<Failure?> review(
    CourierApplication application, {
    required bool approve,
    String reason = '',
  }) async {
    final Either<Failure, Unit> result = await _review(
      application.id,
      approve: approve,
      reason: reason,
    );
    if (isClosed) return null;
    final Failure? failure = result.getLeft().toNullable();
    if (failure == null) await load(silent: true);
    return failure;
  }

  /// A link to a paper's picture, or null when it can't be had.
  Future<String?> paperLink(String path) async =>
      (await _link(path)).toNullable();
}
