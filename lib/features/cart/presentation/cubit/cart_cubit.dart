import 'package:hetta/features/cart/domain/entities/promo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/repositories/cart_repository.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';

/// The app-wide cart ViewModel, shared by the cart screen, the cart badge and
/// the "View cart" bar. Every change is saved on the device.
final class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository) : super(const CartState());

  final CartRepository _repository;

  Future<void> load() async {
    final List<CartItem> items = await _repository.loadCart();
    if (isClosed) return;
    emit(state.copyWith(items: items));
    await refreshPricing();
  }

  /// Reads the delivery rules and membership again. Called at start-up and
  /// whenever the cart or checkout opens, since the user may have signed in
  /// or the shop may have changed its rules.
  Future<void> refreshPricing() async {
    final result = await _repository.loadPricing();
    if (isClosed) return;
    result.fold((_) {}, (pricing) => emit(state.copyWith(pricing: pricing)));
  }

  /// True when [product] comes from another store than what is in the cart;
  /// one order is delivered from one store.
  bool isFromAnotherStore(Product product) =>
      state.items.isNotEmpty &&
      state.items.first.product.storeId != product.storeId;

  Future<void> add(
    Product product, {
    ProductOption? size,
    List<ProductOption> addOns = const [],
    int quantity = 1,
    String note = '',
  }) {
    final CartItem added = CartItem(
      product: product,
      size: size,
      addOns: addOns,
      quantity: quantity,
      note: note.trim(),
    );
    final int index = state.items.indexWhere((item) => item.key == added.key);
    final List<CartItem> items = [...state.items];
    if (index == -1) {
      items.add(added);
    } else {
      items[index] = items[index].withQuantity(
        items[index].quantity + quantity,
      );
    }
    return _update(items);
  }

  Future<void> increment(String key) => _changeQuantity(key, 1);

  Future<void> decrement(String key) => _changeQuantity(key, -1);

  Future<void> remove(String key) =>
      _update([...state.items.where((item) => item.key != key)]);

  /// Puts back a line removed by mistake ("Undo"), where it was.
  Future<void> restore(CartItem item, int index) {
    final List<CartItem> items = [...state.items];
    items.insert(index.clamp(0, items.length), item);
    return _update(items);
  }

  Future<void> clear() async {
    emit(CartState(pricing: state.pricing));
    await _repository.saveCart(const []);
  }

  Future<void> applyPromo(String code) async {
    final String normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return;
    emit(state.copyWith(promoStatus: PromoStatus.checking));
    final result = await _repository.validatePromo(normalized);
    if (isClosed) return;
    result.fold(
      (_) => emit(
        CartState(
          items: state.items,
          promoStatus: PromoStatus.invalid,
          pricing: state.pricing,
        ),
      ),
      (Promo promo) => emit(
        state.copyWith(
          promoCode: normalized,
          promo: promo,
          promoStatus: PromoStatus.applied,
        ),
      ),
    );
  }

  Future<void> _changeQuantity(String key, int delta) {
    final List<CartItem> items = [
      for (final CartItem item in state.items)
        if (item.key != key)
          item
        else if (item.quantity + delta > 0)
          item.withQuantity(item.quantity + delta),
    ];
    return _update(items);
  }

  Future<void> _update(List<CartItem> items) async {
    emit(state.copyWith(items: items));
    await _repository.saveCart(items);
  }
}
