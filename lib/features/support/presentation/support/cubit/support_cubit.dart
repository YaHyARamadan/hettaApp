import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/support/data/support_service.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';

/// ViewModel for the help sheet: the shop's contact channels.
final class SupportCubit extends LoadCubit<SupportContacts> {
  SupportCubit();

  final SupportService _service = SupportService();

  @override
  Future<SupportContacts> request() => _service.getContacts();
}
