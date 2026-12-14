import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/accounts/domain/usecases/accounts_usecases.dart';

/// ViewModel for the customer's Hetta credit, in piasters.
final class CreditCubit extends LoadCubit<int> {
  CreditCubit(this._getCredit);

  final GetMyCreditUseCase _getCredit;

  @override
  Future<Either<Failure, int>> request() => _getCredit();
}
