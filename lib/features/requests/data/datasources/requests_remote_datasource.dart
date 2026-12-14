import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/entities/request_draft.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class RequestsRemoteDataSource {
  /// Places the private order; returns its id.
  Future<String> create(RequestDraft draft);
  Future<List<CustomRequest>> mine();
  Future<List<RequestOffer>> offers(String requestId);
  Future<String> accept(String offerId, String? paymentReference);
  Future<void> cancel(String requestId);
  Future<List<CustomRequest>> open();
  Future<void> offer(String requestId, int items, int extra, String note);
}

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

final class RequestsSupabaseDataSource implements RequestsRemoteDataSource {
  const RequestsSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  /// place_custom_order (migration 0037): an order at once, its delivery
  /// priced by distance; the rider enters what the items cost later.
  Future<String> create(RequestDraft draft) => supabaseGuard(() async {
    final Object? id = await _client.rpc<Object?>(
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

  @override
  Future<List<CustomRequest>> mine() => supabaseGuard(() async {
    final String? me = _client.auth.currentUser?.id;
    final rows = await _client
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

  @override
  Future<List<RequestOffer>> offers(String requestId) =>
      supabaseGuard(() async {
        final rows = await _client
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

  /// The payment method is the request's own (migration 0029); only a
  /// transfer's reference goes with the acceptance.
  @override
  Future<String> accept(String offerId, String? paymentReference) =>
      supabaseGuard(() async {
        final Object? orderId = await _client.rpc<Object?>(
          'accept_request_offer',
          params: {
            'offer_id': int.tryParse(offerId) ?? -1,
            'payment_reference': ?paymentReference,
          },
        );
        return '$orderId';
      });

  @override
  Future<void> cancel(String requestId) => supabaseGuard(
    () => _client
        .from('custom_requests')
        .update({'status': 'cancelled'})
        .eq('id', int.tryParse(requestId) ?? -1),
  );

  @override
  Future<List<CustomRequest>> open() => supabaseGuard(() async {
    final List<dynamic> rows = await _client.rpc<List<dynamic>>(
      'open_requests',
    );
    return [
      for (final row in rows)
        _request({...Map<String, dynamic>.from(row as Map), 'status': 'open'}),
    ];
  });

  /// The delivery fee is written by the database from the distance
  /// (price_request_offer, migration 0025); the rider sends only the items
  /// and their raise.
  @override
  Future<void> offer(String requestId, int items, int extra, String note) =>
      supabaseGuard(
        () => _client.from('request_offers').upsert({
          'request_id': int.tryParse(requestId) ?? -1,
          'rider_id': _client.auth.currentUser?.id,
          'items_piasters': items,
          'delivery_piasters': 0,
          'extra_piasters': extra,
          'note': note,
        }, onConflict: 'request_id,rider_id'),
      );
}
