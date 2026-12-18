import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/accounts/data/accounts_service.dart';

/// ViewModel for the customer's Hetta credit, in piasters.
final class CreditCubit extends LoadCubit<int> {
  CreditCubit();

  final AccountsService _service = AccountsService();

  @override
  Future<int> request() => _service.myCredit();
}
