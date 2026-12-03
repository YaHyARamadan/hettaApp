import 'package:hetta/features/support/data/datasources/support_remote_datasource.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';

final class SupportFakeDataSource implements SupportRemoteDataSource {
  const SupportFakeDataSource();

  @override
  Future<SupportContacts> getContacts() async => const SupportContacts(
    phone: '+20 100 000 0000',
    whatsApp: '+20 100 000 0000',
    email: 'help@example.com',
  );
}
