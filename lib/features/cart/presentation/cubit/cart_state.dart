import 'package:hetta/features/cart/domain/entities/promo.dart';
import 'package:equatable/equatable.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/cart_summary.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';

enum PromoStatus { none, checking, applied, invalid }

final class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.promoCode,
    this.promo = Promo.none,
    this.promoStatus = PromoStatus.none,
    this.pricing = Pricing.none,
  });

  final List<CartItem> items;
  final String? promoCode;
  final Promo promo;
  final PromoStatus promoStatus;
  final Pricing pricing;

  bool get isEmpty => items.isEmpty;

  int get itemCount =>
      items.fold(0, (int sum, CartItem item) => sum + item.quantity);

  CartSummary get summary =>
      CartSummary.of(items, pricing: pricing, promo: promo);

  /// The summary with the server's delivery price for the chosen address.
  CartSummary summaryWith(int? quotedDeliveryFee) => CartSummary.of(
    items,
    pricing: pricing,
    promo: promo,
    quotedDeliveryFee: quotedDeliveryFee,
  );

  CartState copyWith({
    List<CartItem>? items,
    String? promoCode,
    Promo? promo,
    PromoStatus? promoStatus,
    Pricing? pricing,
  }) => CartState(
    items: items ?? this.items,
    promoCode: promoCode ?? this.promoCode,
    promo: promo ?? this.promo,
    promoStatus: promoStatus ?? this.promoStatus,
    pricing: pricing ?? this.pricing,
  );

  @override
  List<Object?> get props => [items, promoCode, promo, promoStatus, pricing];
}
