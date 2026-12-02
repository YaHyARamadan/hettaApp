import 'package:equatable/equatable.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/cart_summary.dart';

enum PromoStatus { none, checking, applied, invalid }

final class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.promoCode,
    this.promoPercent = 0,
    this.promoStatus = PromoStatus.none,
  });

  final List<CartItem> items;
  final String? promoCode;
  final int promoPercent;
  final PromoStatus promoStatus;

  bool get isEmpty => items.isEmpty;

  int get itemCount =>
      items.fold(0, (int sum, CartItem item) => sum + item.quantity);

  CartSummary get summary => CartSummary.of(items, promoPercent: promoPercent);

  CartState copyWith({
    List<CartItem>? items,
    String? promoCode,
    int? promoPercent,
    PromoStatus? promoStatus,
  }) => CartState(
    items: items ?? this.items,
    promoCode: promoCode ?? this.promoCode,
    promoPercent: promoPercent ?? this.promoPercent,
    promoStatus: promoStatus ?? this.promoStatus,
  );

  @override
  List<Object?> get props => [items, promoCode, promoPercent, promoStatus];
}
