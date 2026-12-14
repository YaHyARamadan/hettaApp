import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/accounts/domain/usecases/accounts_usecases.dart';

/// ViewModel for deleting one's own account. Its state is whether the
/// request is running.
final class DeleteAccountCubit extends Cubit<bool> {
  DeleteAccountCubit(this._delete) : super(false);

  final DeleteMyAccountUseCase _delete;

  /// Null when the account was erased.
  Future<Failure?> delete() async {
    if (state) return null;
    emit(true);
    final result = await _delete();
    if (isClosed) return null;
    emit(false);
    return result.getLeft().toNullable();
  }
}
