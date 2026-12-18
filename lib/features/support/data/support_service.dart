import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';

class SupportService {
  Future<SupportContacts> getContacts() => supabaseGuard(() async {
    final Map<String, dynamic> row = await AppServices.supabase
        .from('app_settings')
        .select('support_phone,support_whatsapp,support_email')
        .single();
    return SupportContacts(
      phone: '${row['support_phone'] ?? ''}'.trim(),
      whatsApp: '${row['support_whatsapp'] ?? ''}'.trim(),
      email: '${row['support_email'] ?? ''}'.trim(),
    );
  });
}
