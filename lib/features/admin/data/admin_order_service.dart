import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';

class AdminOrderService {
  static const int minReason = 3;

  Future<OrderFile> file(String orderId) => supabaseGuard(() async {
    final Object? json = await AppServices.supabase.rpc<Object?>(
      'admin_order_details',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    );
    if (json is! Map) throw const FormatException('No order file.');
    return OrderFile.fromJson(Map<String, dynamic>.from(json));
  });

  Future<void> cancel(String orderId, String reason) async {
    final String why = reason.trim();
    if (why.length < minReason) throw const ValidationFailure('reason');
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'admin_cancel_order',
        params: {'order_id': int.tryParse(orderId) ?? -1, 'reason': why},
      ),
    );
  }
}
