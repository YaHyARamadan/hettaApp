import 'package:hetta/shared/domain/entities/price_change.dart';

/// Reads price changes from a `price_changes` row or from the body of a
/// 'price' chat message: `<id>|<old total>|<new total>|<status>|<reason>`.
abstract final class PriceChangeModel {
  static PriceChange fromRow(Map<String, dynamic> row) => PriceChange(
    id: '${row['id']}',
    oldTotalInPiasters: int.tryParse('${row['old_total_piasters']}') ?? 0,
    newTotalInPiasters: int.tryParse('${row['new_total_piasters']}') ?? 0,
    status: PriceChangeStatus.parse(row['status']),
    reason: '${row['reason'] ?? ''}',
  );

  static PriceChange? fromChatBody(String body) {
    final List<String> parts = body.split('|');
    if (parts.length < 4) return null;
    return PriceChange(
      id: parts[0],
      oldTotalInPiasters: int.tryParse(parts[1]) ?? 0,
      newTotalInPiasters: int.tryParse(parts[2]) ?? 0,
      status: PriceChangeStatus.parse(parts[3]),
      reason: parts.skip(4).join('|'),
    );
  }
}
