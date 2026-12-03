import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/data/models/payment_method_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

final class PaymentSupabaseDataSource implements PaymentRemoteDataSource {
  const PaymentSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() =>
      supabaseGuard(() async {
        final rows = await _client
            .from('payment_methods')
            .select('id,type')
            .order('sort', ascending: true);
        return rows.map(PaymentMethodModel.fromJson).toList();
      });
}
