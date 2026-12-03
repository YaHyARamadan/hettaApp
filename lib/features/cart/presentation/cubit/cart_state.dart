import 'package:equatable/equatable.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/cart_summary.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';

enum PromoStatus { none, checking, applied, invalid }

final class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.promoCode,
    this.promoPercent = 0,
    this.promoStatus = PromoStatus.none,
    this.pricing = Pricing.none,
  });

  final List<CartItem> items;
  final String? promoCode;
  final int promoPercent;
  final PromoStatus promoStatus;
  final Pricing pricing;

  bool get isEmpty => items.isEmpty;

  int get itemCount =>
      items.fold(0, (int sum, CartItem item) => sum + item.quantity);

  CartSummary get summary =>
      CartSummary.of(items, pricing: pricing, promoPercent: promoPercent);

  CartState copyWith({
    List<CartItem>? items,
    String? promoCode,
    int? promoPercent,
    PromoStatus? promoStatus,
    Pricing? pricing,
  }) => CartState(
    items: items ?? this.items,
    promoCode: promoCode ?? this.promoCode,
    promoPercent: promoPercent ?? this.promoPercent,
    promoStatus: promoStatus ?? this.promoStatus,
    pricing: pricing ?? this.pricing,
  );

  @override
  List<Object?> get props => [
    items,
    promoCode,
    promoPercent,
    promoStatus,
    pricing,
  ];
}
