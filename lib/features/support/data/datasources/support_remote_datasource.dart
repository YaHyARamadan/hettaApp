import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class SupportRemoteDataSource {
  Future<SupportContacts> getContacts();
}

final class SupportSupabaseDataSource implements SupportRemoteDataSource {
  const SupportSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<SupportContacts> getContacts() => supabaseGuard(() async {
    final Map<String, dynamic> row = await _client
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
