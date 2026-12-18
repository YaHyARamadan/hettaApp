import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';

class PaymentService {
  Future<List<PaymentMethod>> getPaymentMethods() => supabaseGuard(() async {
    final rows = await AppServices.supabase
        .from('payment_methods')
        .select('*')
        .order('sort', ascending: true);
    return [
      for (final row in rows)
        if (PaymentMethod.fromJsonOrNull(row)
            case final PaymentMethod method)
          method,
    ];
  });

  String? preferredMethodId() =>
      AppServices.storage.getPreferredPaymentMethod();

  Future<void> setPreferredMethod(String methodId) =>
      AppServices.storage.setPreferredPaymentMethod(methodId);
}
