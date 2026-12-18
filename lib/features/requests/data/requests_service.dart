import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/entities/request_draft.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

int? _int(Object? v) => v == null ? null : int.tryParse('$v');

GeoPoint? _point(Object? lat, Object? lng) =>
    lat is num && lng is num ? GeoPoint(lat.toDouble(), lng.toDouble()) : null;

CustomRequest _request(Map<String, dynamic> row) => CustomRequest(
  id: '${row['id']}',
  description: '${row['description'] ?? ''}',
  pickupLabel: '${row['pickup_label'] ?? ''}',
  pickup: _point(row['pickup_lat'], row['pickup_lng']) ?? const GeoPoint(0, 0),
  status: RequestStatus.parse(row['status']),
  createdAt:
      DateTime.tryParse('${row['created_at']}')?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0),
  orderId: row['order_id'] == null ? null : '${row['order_id']}',
  dropLabel: '${row['drop_label'] ?? ''}',
  drop: _point(row['drop_lat'], row['drop_lng']),
  myOfferInPiasters: _int(row['my_offer_piasters']),
  myExtraInPiasters: _int(row['my_extra_piasters']),
  distanceKm: (row['distance_km'] as num?)?.toDouble(),
  companyDeliveryInPiasters: _int(row['delivery_piasters']),
  offerCount: _int(row['offers']) ?? 0,
  kind: RequestKind.parse(row['kind']),
  paymentMethodId: '${row['payment_method'] ?? 'cash'}',
  customerName: '${row['customer_name'] ?? ''}',
  customerRating: double.tryParse('${row['customer_rating']}'),
  customerRatings: _int(row['customer_ratings']) ?? 0,
);

class RequestsService {
  static const int minDescription = 3;
  static const int minReference = 4;
  static const int maxExtraInPiasters = 100000;

  bool shouldShowIntro() => !AppServices.storage.getRequestIntroSeen();

  Future<void> markIntroSeen() => AppServices.storage.setRequestIntroSeen();

  Future<String> create({
    required String description,
    required RequestKind? kind,
    required PickupPoint? pickup,
    required String? addressId,
    required String? paymentMethodId,
    String? placeId,
  }) async {
    final String text = description.trim();
    if (text.length < minDescription ||
        kind == null ||
        pickup == null ||
        addressId == null ||
        paymentMethodId == null) {
      throw const ValidationFailure('Describe it, pick where from and to.');
    }
    final RequestDraft draft = RequestDraft(
      description: text,
      kind: kind,
      pickup: pickup,
      addressId: addressId,
      paymentMethodId: paymentMethodId,
      placeId: placeId,
    );
    return supabaseGuard(() async {
      final Object? id = await AppServices.supabase.rpc<Object?>(
        'place_custom_order',
        params: {
          'description': draft.description,
          'kind': draft.kind.name,
          'address_id': draft.addressId,
          'payment_method_id': draft.paymentMethodId,
          'pickup_lat': draft.pickup.point.latitude,
          'pickup_lng': draft.pickup.point.longitude,
          'pickup_label': draft.pickup.label,
        },
      );
      return '$id';
    });
  }

  Future<List<CustomRequest>> mine() => supabaseGuard(() async {
    final String? me = AppServices.supabase.auth.currentUser?.id;
    final rows = await AppServices.supabase
        .from('custom_requests')
        .select('*, offers:request_offers(count)')
        .eq('user_id', me ?? '')
        .order('created_at', ascending: false);
    return [
      for (final row in rows)
        _request({
          ...row,
          'offers': ((row['offers'] as List?)?.firstOrNull as Map?)?['count'],
        }),
    ];
  });

  Future<List<RequestOffer>> offers(String requestId) =>
      supabaseGuard(() async {
        final rows = await AppServices.supabase
            .from('request_offers')
            .select(
              'id,items_piasters,delivery_piasters,extra_piasters,note,'
              'rider:profiles(full_name)',
            )
            .eq('request_id', int.tryParse(requestId) ?? -1)
            .eq('status', 'pending')
            .order('created_at', ascending: true);
        return [
          for (final row in rows)
            RequestOffer(
              id: '${row['id']}',
              riderName: '${(row['rider'] as Map?)?['full_name'] ?? ''}',
              itemsInPiasters: _int(row['items_piasters']) ?? 0,
              deliveryInPiasters: _int(row['delivery_piasters']) ?? 0,
              extraInPiasters: _int(row['extra_piasters']) ?? 0,
              note: '${row['note'] ?? ''}',
            ),
        ];
      });

  Future<String> accept(
    String offerId, {
    bool needsReference = false,
    String? paymentReference,
  }) async {
    final String reference = paymentReference?.trim() ?? '';
    if (needsReference && reference.length < minReference) {
      throw const ValidationFailure('Enter the transfer reference.');
    }
    return supabaseGuard(() async {
      final Object? orderId = await AppServices.supabase.rpc<Object?>(
        'accept_request_offer',
        params: {
          'offer_id': int.tryParse(offerId) ?? -1,
          if (reference.isNotEmpty) 'payment_reference': reference,
        },
      );
      return '$orderId';
    });
  }

  Future<void> cancel(String requestId) => supabaseGuard(
    () => AppServices.supabase
        .from('custom_requests')
        .update({'status': 'cancelled'})
        .eq('id', int.tryParse(requestId) ?? -1),
  );

  Future<List<CustomRequest>> open() => supabaseGuard(() async {
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
      'open_requests',
    );
    return [
      for (final row in rows)
        _request({...Map<String, dynamic>.from(row as Map), 'status': 'open'}),
    ];
  });

  Future<void> offer({
    required String requestId,
    required int itemsInPiasters,
    required int extraInPiasters,
    String note = '',
  }) async {
    if (itemsInPiasters < 0 ||
        extraInPiasters < 0 ||
        extraInPiasters > maxExtraInPiasters) {
      throw const ValidationFailure('Enter a valid price.');
    }
    await supabaseGuard(
      () => AppServices.supabase.from('request_offers').upsert({
        'request_id': int.tryParse(requestId) ?? -1,
        'rider_id': AppServices.supabase.auth.currentUser?.id,
        'items_piasters': itemsInPiasters,
        'delivery_piasters': 0,
        'extra_piasters': extraInPiasters,
        'note': note.trim(),
      }, onConflict: 'request_id,rider_id'),
    );
  }
}
