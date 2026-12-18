import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/accounts/data/accounts_service.dart';

/// ViewModel for deleting one's own account. Its state is whether the
/// request is running.
final class DeleteAccountCubit extends Cubit<bool> {
  DeleteAccountCubit() : super(false);

  final AccountsService _service = AccountsService();

  Future<Failure?> delete() async {
    if (state) return null;
    emit(true);
    try {
      await _service.deleteMyAccount();
      if (!isClosed) emit(false);
      return null;
    } catch (error) {
      if (!isClosed) emit(false);
      return toFailure(error);
    }
  }
}
