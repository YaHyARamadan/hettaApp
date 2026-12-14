import 'package:hetta/features/requests/data/datasources/requests_remote_datasource.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/entities/request_draft.dart';

/// Test-only data source: keeps the requests it is sent in memory, answers
/// each with one rider's price and records what an acceptance sent.
final class RequestsMockDataSource implements RequestsRemoteDataSource {
  RequestsMockDataSource();

  final List<RequestDraft> created = [];

  /// Offer id → the transfer reference sent with its acceptance.
  final Map<String, String?> accepted = {};

  CustomRequest _toRequest(int i, RequestDraft draft) => CustomRequest(
    id: 'r$i',
    description: draft.description,
    pickupLabel: draft.pickup.label,
    pickup: draft.pickup.point,
    status: accepted.isEmpty ? RequestStatus.open : RequestStatus.accepted,
    createdAt: DateTime(2026, 12, 7, 12),
    kind: draft.kind,
    paymentMethodId: draft.paymentMethodId,
    offerCount: 1,
  );

  @override
  Future<String> create(RequestDraft draft) async {
    created.add(draft);
    return '${12400 + created.length}';
  }

  @override
  Future<List<CustomRequest>> mine() async => [
    for (final (int i, RequestDraft draft) in created.indexed)
      _toRequest(i, draft),
  ];

  @override
  Future<List<RequestOffer>> offers(String requestId) async => const [
    RequestOffer(
      id: 'o1',
      riderName: 'Mahmoud',
      itemsInPiasters: 5000,
      deliveryInPiasters: 2000,
      note: '',
    ),
  ];

  @override
  Future<String> accept(String offerId, String? paymentReference) async {
    accepted[offerId] = paymentReference;
    return '9001';
  }

  @override
  Future<void> cancel(String requestId) async {}

  @override
  Future<List<CustomRequest>> open() => mine();

  @override
  Future<void> offer(
    String requestId,
    int items,
    int extra,
    String note,
  ) async {}
}
