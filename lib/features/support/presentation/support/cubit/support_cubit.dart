import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';
import 'package:hetta/features/support/domain/usecases/get_support_contacts_usecase.dart';

/// ViewModel for the help sheet: the shop's contact channels.
final class SupportCubit extends LoadCubit<SupportContacts> {
  SupportCubit(this._getContacts);

  final GetSupportContactsUseCase _getContacts;

  @override
  Future<Either<Failure, SupportContacts>> request() => _getContacts();
}
