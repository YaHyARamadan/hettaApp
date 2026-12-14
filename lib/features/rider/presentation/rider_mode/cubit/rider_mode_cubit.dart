import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';

/// ViewModel for switching a rider between delivering and shopping as a
/// customer. The state is true while the switch is saving.
final class RiderModeCubit extends Cubit<bool> {
  RiderModeCubit(this._setOnline, this._session) : super(false);

  final SetRiderOnlineUseCase _setOnline;
  final AuthSession _session;

  bool get isShopping => _session.isShopping;

  /// Goes offline first, so no order waits for a rider who is shopping.
  /// Returns the failure, if any; the mode stays as it was then.
  Future<Failure?> shop() async {
    if (state) return null;
    emit(true);
    final result = await _setOnline(false);
    if (isClosed) return null;
    emit(false);
    final Failure? failure = result.getLeft().toNullable();
    if (failure == null) _session.setShopping(true);
    return failure;
  }

  /// Back to the rider's app; they go online from its Home.
  void ride() => _session.setShopping(false);
}
